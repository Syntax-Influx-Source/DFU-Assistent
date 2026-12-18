import Foundation
import IOKit

// Resolve Apple's locally installed MobileDevice framework only. We never load a
// library from the current directory and never issue restore or erase requests.
private typealias Reference = UnsafeRawPointer
private typealias Operation = @convention(c) (Reference) -> Int32
private typealias List = @convention(c) () -> Unmanaged<CFArray>?
private typealias Identifier = @convention(c) (Reference) -> Unmanaged<CFString>?
private typealias Value = @convention(c) (Reference, CFString?, CFString) -> Unmanaged<CFTypeRef>?
private typealias OpenRecovery = @convention(c) (io_service_t) -> Unmanaged<CFTypeRef>?
private typealias AutoBoot = @convention(c) (Reference, UInt8) -> Int32
private typealias ChipNumber = @convention(c) (Reference) -> UInt64

// Do not send a command if the user stopped while the OS was connecting.
final class Request: @unchecked Sendable {
  private let lock = NSLock()
  private var stopped = false
  func cancel() { lock.withLock { stopped = true } }
  func validate() throws {
    if lock.withLock({ stopped }) { throw LinkError(.cancelled) }
  }
}

enum Mobile {
  private static let handle: UnsafeMutableRawPointer? = {
    for base in ["/Library/Apple/System/Library", "/System/Library"] {
      if let h = dlopen(
        base + "/PrivateFrameworks/MobileDevice.framework/MobileDevice", RTLD_NOW | RTLD_LOCAL)
      {
        return h
      }
    }
    return nil
  }()
  private static func symbol<T>(_ name: String, _: T.Type) throws -> T {
    guard let handle, let p = dlsym(handle, name) else {
      throw LinkError(.missingAPI, detail: " (\(name))")
    }
    return unsafeBitCast(p, to: T.self)
  }

  static func checkSupport() throws {
    _ = try symbol("AMDeviceEnterRecovery", Operation.self)
    _ = try symbol("AMRecoveryModeDeviceCreateWithIOService", OpenRecovery.self)
    _ = try symbol("AMRecoveryModeDeviceSetAutoBoot", AutoBoot.self)
    _ = try symbol("AMRecoveryModeDeviceReboot", Operation.self)
    _ = try symbol("AMRecoveryModeDeviceGetECID", ChipNumber.self)
  }

  struct Info {
    let phone: Phone
    let paired: Bool
  }
  static func inspect(_ phone: Phone) throws -> Info { try normal(phone, request: nil) }
  static func enterRecovery(_ phone: Phone, _ ticket: Request) throws {
    _ = try normal(phone, request: ticket)
  }

  private static func normal(_ phone: Phone, request: Request?) throws -> Info {
    guard phone.canInspect, let udid = phone.udid, phone.stillAttached(to: Phone.connected())
    else { throw LinkError.changed }
    try checkSupport()
    let devices = try symbol("AMDCreateDeviceList", List.self)
    let interface = try symbol("AMDeviceGetInterfaceType", Operation.self)
    let identifier = try symbol("AMDeviceCopyDeviceIdentifier", Identifier.self)
    let connect = try symbol("AMDeviceConnect", Operation.self)
    let disconnect = try symbol("AMDeviceDisconnect", Operation.self)
    let paired = try symbol("AMDeviceIsPaired", Operation.self)
    let value = try symbol("AMDeviceCopyValue", Value.self)
    let recovery = try symbol("AMDeviceEnterRecovery", Operation.self)
    let unavailable = LinkError(.trust)
    guard let list = devices()?.takeRetainedValue() else { throw unavailable }
    defer { withExtendedLifetime(list) {} }
    for i in 0..<CFArrayGetCount(list) {
      guard let ref = CFArrayGetValueAtIndex(list, i), interface(ref) == 1,
        let id = identifier(ref)?.takeRetainedValue() as String?
      else { continue }
      guard Phone.normalizedUDID(id) == udid else { continue }
      let r = connect(ref)
      guard r == 0 else { throw LinkError(.checkFinder, r) }
      defer { _ = disconnect(ref) }
      guard let type = value(ref, nil, "ProductType" as CFString)?.takeRetainedValue() as? String
      else { throw unavailable }
      guard IPhoneModel.find(product: type) != nil else { throw LinkError(.unsupported) }
      let chipID = value(ref, nil, "UniqueChipID" as CFString)?.takeRetainedValue() as? NSNumber
      if udid.count == 40 && chipID == nil { throw unavailable }
      guard let resolved = phone.identified(product: type, uniqueChipID: chipID?.uint64Value),
        phone.stillAttached(to: Phone.connected())
      else { throw LinkError.changed }
      let info = Info(phone: resolved, paired: paired(ref) != 0)
      if let request {
        guard phone.sameDevice(as: resolved), phone.stillAttached(to: Phone.connected())
        else { throw LinkError.changed }
        try request.validate()
        let status = recovery(ref)
        if status != 0 { throw LinkError(.refused, status) }
      }
      return info
    }
    throw unavailable
  }

  // Keep the connection alive through the countdown. All preparation precedes
  // the timed reboot, so detecting DFU does not depend on the command returning.
  final class Recovery: @unchecked Sendable {
    private let device: CFTypeRef
    private let phone: Phone
    private let reboot: Operation

    init(_ phone: Phone, _ ticket: Request) throws {
      guard phone.supported, phone.mode == .recovery, let ecid = phone.ecid,
        Phone.connected() == [phone]
      else { throw LinkError.changed }
      let create = try symbol("AMRecoveryModeDeviceCreateWithIOService", OpenRecovery.self)
      let auto = try symbol("AMRecoveryModeDeviceSetAutoBoot", AutoBoot.self)
      let identity = try symbol("AMRecoveryModeDeviceGetECID", ChipNumber.self)
      reboot = try symbol("AMRecoveryModeDeviceReboot", Operation.self)
      let service = IOServiceGetMatchingService(
        kIOMainPortDefault, IORegistryEntryIDMatching(phone.entry))
      guard service != 0 else { throw LinkError.changed }
      defer { IOObjectRelease(service) }
      guard Phone.read(service) == phone else { throw LinkError.changed }
      guard let object = create(service)?.takeRetainedValue() else {
        throw LinkError(.busy)
      }
      device = object
      self.phone = phone
      let raw = Unmanaged.passUnretained(object).toOpaque()
      guard identity(raw) == ecid, Phone.connected() == [phone] else { throw LinkError.changed }
      // Restore normal startup on the next boot, including after leaving DFU.
      try ticket.validate()
      let status = auto(raw, 1)
      guard status == 0 else { throw LinkError(.autoFailed, status) }
    }

    func restart(_ ticket: Request) throws {
      guard Phone.connected() == [phone] else { throw LinkError.changed }
      try ticket.validate()
      let status = withExtendedLifetime(device) {
        reboot(Unmanaged.passUnretained(device).toOpaque())
      }
      if status != 0 { throw LinkError(.restartFailed, status) }
    }
  }
}
