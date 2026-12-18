import Foundation
import IOKit

enum Mode {
  case ios, recovery, dfu
  var title: String {
    switch self {
    case .ios: t(.ios)
    case .recovery: t(.recovery)
    case .dfu: "DFU"
    }
  }
}

struct Phone: Equatable {
  let entry: UInt64
  let pid: UInt16
  let mode: Mode
  private(set) var chip: UInt64?
  private(set) var board: UInt64?
  private(set) var ecid: UInt64?
  let isPhone: Bool
  let udid: String?

  // The A11 generation uses an opaque 40-digit UDID. Newer devices expose
  // the chip ID and ECID with an optional dash between the two parts.
  static func normalizedUDID(_ raw: String) -> String? {
    var id = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if id.count == 25 && id.dropFirst(8).first == "-" {
      id.remove(at: id.index(id.startIndex, offsetBy: 8))
    }
    guard id.count == 40 || id.count == 24,
      id.allSatisfy({ $0.isASCII && $0.isHexDigit }), id.contains(where: { $0 != "0" })
    else { return nil }
    return id.lowercased()
  }

  init?(entry: UInt64, vendor: UInt16, pid: UInt16, name: String, serial: String) {
    guard vendor == 0x05AC else { return nil }
    self.pid = pid
    self.entry = entry
    switch pid {
    case 0x1227: mode = .dfu
    case 0x1280...0x1283: mode = .recovery
    case 0x1290...0x12bf
    where name.contains("iPhone") || name.contains("iPad") || name.contains("iPod"):
      mode = .ios
    default: return nil
    }
    if mode == .ios {
      udid = Self.normalizedUDID(serial)
      if let udid, udid.count == 24 {
        chip = UInt64(udid.prefix(8), radix: 16)
        ecid = UInt64(udid.suffix(16), radix: 16)
      }
      isPhone = name.contains("iPhone")
    } else {
      udid = nil
      let parts = serial.split(whereSeparator: { $0.isWhitespace || $0 == "\0" })
      func field(_ key: String) -> UInt64? {
        let items = parts.filter { $0.hasPrefix(key) }
        guard items.count == 1, let hex = items.first?.dropFirst(key.count),
          hex.allSatisfy({ $0.isASCII && $0.isHexDigit }) else { return nil }
        return UInt64(hex, radix: 16)
      }
      chip = field("CPID:")
      board = field("BDID:")
      ecid = field("ECID:")
      isPhone = IPhoneModel.find(chip: chip, board: board) != nil
    }
  }

  var model: IPhoneModel? { IPhoneModel.find(chip: chip, board: board) }
  var supported: Bool { isPhone && model != nil && (ecid ?? 0) != 0 }
  var name: String { model?.name ?? (isPhone ? "iPhone" : t(.device)) }
  var canInspect: Bool {
    guard mode == .ios, isPhone, let udid else { return false }
    if udid.count == 40 { return true }
    return (ecid ?? 0) != 0 && IPhoneModel.all.contains { $0.chip == chip }
  }

  // Never infer an iOS device's model from the chip alone. Verify ProductType
  // on the exact USB connection and obtain the missing ECID on older iPhones.
  func identified(product: String, uniqueChipID: UInt64?) -> Phone? {
    guard canInspect, let model = IPhoneModel.find(product: product),
      udid?.count != 40 || uniqueChipID != nil,
      chip == nil || chip == model.chip,
      board == nil || board == model.board,
      let id = ecid ?? uniqueChipID, id != 0,
      uniqueChipID == nil || uniqueChipID == id else { return nil }
    var result = self
    result.chip = model.chip
    result.board = model.board
    result.ecid = id
    return result
  }

  // The registry entry identifies one attachment. It changes on reboot.
  func stillAttached(to devices: [Phone]) -> Bool {
    guard devices.count == 1, let raw = devices.first else { return false }
    if mode != .ios { return self == raw }
    return raw.canInspect && entry == raw.entry && pid == raw.pid && udid == raw.udid
  }

  func sameDevice(as other: Phone) -> Bool {
    supported && other.supported && ecid == other.ecid && model == other.model
  }
  var productCode: String { String(format: "0x%04X", pid) }

  static func read(_ service: io_service_t) -> Phone? {
    func value(_ key: String) -> AnyObject? {
      IORegistryEntryCreateCFProperty(service, key as CFString, kCFAllocatorDefault, 0)?
        .takeRetainedValue()
    }
    guard let vid = value("idVendor") as? NSNumber, vid.uint16Value == 0x05ac,
      let pid = value("idProduct") as? NSNumber
    else { return nil }
    var entryID: UInt64 = 0
    guard IORegistryEntryGetRegistryEntryID(service, &entryID) == KERN_SUCCESS else { return nil }
    let name = (value("USB Product Name") ?? value("kUSBProductString")) as? String ?? ""
    let serial = (value("USB Serial Number") ?? value("kUSBSerialNumberString")) as? String ?? ""
    return Phone(
      entry: entryID, vendor: vid.uint16Value, pid: pid.uint16Value, name: name, serial: serial)
  }

  static func connected() -> [Phone] {
    var iterator: io_iterator_t = 0
    guard
      IOServiceGetMatchingServices(
        kIOMainPortDefault, IOServiceMatching("IOUSBHostDevice"),
        &iterator) == KERN_SUCCESS
    else { return [] }
    defer { IOObjectRelease(iterator) }
    var phones = [Phone]()
    while true {
      let service = IOIteratorNext(iterator)
      guard service != 0 else { break }
      defer { IOObjectRelease(service) }
      if let phone = Self.read(service) { phones.append(phone) }
    }
    return phones.sorted { $0.entry < $1.entry }
  }
}

struct LinkError: LocalizedError {
  let notice: Notice
  var errorDescription: String? { notice.text }
  init(_ key: TextKey, _ code: Int32? = nil, detail: String = "") {
    notice = Notice(key, code.map { String(format: " (0x%08X)", UInt32(bitPattern: $0)) } ?? detail)
  }
  static let changed = LinkError(.changed)
  static func notice(for error: Error) -> Notice {
    (error as? LinkError)?.notice ?? Notice(.noResponse)
  }
}
