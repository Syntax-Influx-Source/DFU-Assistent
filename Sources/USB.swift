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
  let chip: UInt64?
  let board: UInt64?
  let ecid: UInt64?
  let isPhone: Bool

  static let models: [UInt64: String] = [
    0x0A: "iPhone 12 mini", 0x0C: "iPhone 12", 0x0E: "iPhone 12 Pro", 0x08: "iPhone 12 Pro Max",
  ]
  static let types: [String: UInt64] = [
    "iPhone13,1": 0x0A, "iPhone13,2": 0x0C, "iPhone13,3": 0x0E, "iPhone13,4": 0x08,
  ]

  init?(entry: UInt64, vendor: UInt16, pid: UInt16, name: String, serial: String) {
    guard vendor == 0x05AC else { return nil }
    self.pid = pid
    self.entry = entry
    switch pid {
    case 0x1227: mode = .dfu
    case 0x1280...0x1283: mode = .recovery
    case 0x1290...0x12af
    where name.contains("iPhone") || name.contains("iPad") || name.contains("iPod"):
      mode = .ios
    default: return nil
    }
    if mode == .ios {
      let udid = serial.replacingOccurrences(of: "-", with: "")
      chip = udid.count == 24 ? UInt64(udid.prefix(8), radix: 16) : nil
      ecid = udid.count == 24 ? UInt64(udid.suffix(16), radix: 16) : nil
      board = nil
      isPhone = name.contains("iPhone")
    } else {
      func field(_ key: String) -> UInt64? {
        let item = serial.split(whereSeparator: { $0.isWhitespace || $0 == "\0" })
          .first(where: { $0.hasPrefix(key) })
        guard let hex = item?.dropFirst(key.count) else { return nil }
        return UInt64(hex, radix: 16)
      }
      chip = field("CPID:")
      board = field("BDID:")
      ecid = field("ECID:")
      isPhone = chip == 0x8101 && board.flatMap { Self.models[$0] } != nil
    }
  }

  var supported: Bool { isPhone && chip == 0x8101 && (ecid ?? 0) != 0 }
  var name: String {
    if let board, supported, let model = Self.models[board] { return model }
    return supported ? "iPhone 12" : (isPhone ? "iPhone" : t(.device))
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
