import Foundation

var count = 0
func expect(_ test: Bool, _ info: String) {
  guard test else { fatalError("Failed: \(info)") }
  count += 1
}
func sample(
  _ pid: UInt16 = 0x1281, _ entry: UInt64 = 20,
  _ extra: String = "8101 BDID:0C ECID:0000000000000012"
) -> Phone {
  Phone(
    entry: entry, vendor: 0x05ac, pid: pid, name: "iPhone",
    serial: "CPID:" + extra + " SRTG:[iBoot]")!
}
let attached = Phone(
  entry: 1, vendor: 0x05ac, pid: 0x12A8, name: "iPhone", serial: "00008101-0000000000000012")!
let normal = attached.identified(product: "iPhone13,2", uniqueChipID: 0x12)!
let other = sample(0x1227, 42, "8101 BDID:0C ECID:13")
let unknown = sample(0x1227, 42, "8101 BDID:01 ECID:12")
let recovery = sample()
let dfu = sample(0x1227, 21)
expect(normal.mode == .ios && normal.supported, "normal USB product ID")
expect(dfu.mode == .dfu && dfu.ecid == normal.ecid && dfu.name == "iPhone 12", "DFU and identity")
expect(Phone(entry: 9, vendor: 1, pid: 0x1227, name: "", serial: "") == nil, "other vendor")
expect(!unknown.supported, "other model")
expect(!sample(0x1281, 21, "8101 BDID:0C").supported, "identity required")
for pid: UInt16 in 0x1280...0x1283 { expect(sample(pid).mode == .recovery, "recovery mode") }
func sent() -> Attempt {
  var a = Attempt(recovery, 0)
  expect(a.tick(at: 0, phones: [recovery]).step == .ready, "countdown")
  expect(a.tick(at: 5, phones: [recovery]).step == .both, "both buttons")
  expect(!a.tick(at: 6.95, phones: [recovery]).restart, "too early")
  expect(a.tick(at: 7, phones: [recovery]).restart, "single restart")
  expect(!a.tick(at: 7.01, phones: [recovery]).restart, "no repeat restart")
  return a
}
var live = sent()
expect(live.tick(at: 7.5, phones: []).step == .both, "temporary disconnect")
expect(live.tick(at: 9, phones: []).step == .lower, "volume down")
expect(live.tick(at: 11, phones: [dfu]).step == .done, "early success")
for start in [normal, unknown, dfu] {
  var a = Attempt(start, 0)
  expect(a.tick(at: 7, phones: [start]).step == .interrupted, "reject other starting modes")
}
for input in [[], [other], [normal], [recovery, dfu], [unknown]] {
  var a = Attempt(recovery, 0)
  expect(!a.tick(at: 7, phones: input).restart, "abort on device change")
}
var late = Attempt(recovery, 0)
expect(late.tick(at: 20, phones: [recovery]).step == .interrupted, "reject late command")
var b = sent()
expect(b.tick(at: 19, phones: []).step == .verifying, "verification")
expect(b.tick(at: 39, phones: []).step == .failed, "timeout")
expect(b.tick(at: 40, phones: [normal]).step == .failed, "back in iOS")
expect(b.tick(at: 40, phones: [sample(0x1281, 25)]).step == .failed, "back in recovery")
expect(b.tick(at: 40, phones: [other]).step == .interrupted, "another device in DFU")

// Exercise the entire mapping in both directions, including changes in the
// USB registry entry and the gap in enumeration while the phone reboots.
let catalog = IPhoneModel.all
expect(catalog.count == 45, "catalog of hardware variants")
expect(Set(catalog.map(\.product)).count == catalog.count, "unique product types")
expect(Set(catalog.map(\.name)).count == 40, "model names, grouping regional variants")
expect(catalog.filter(\.hasTopVolumeButtons).map(\.name) == ["iPhone Duo"], "top buttons")
let legacy = "0123456789abcdef0123456789abcdef01234567"
for model in catalog {
  let label = model.product
  let chip = String(model.chip, radix: 16)
  let board = String(model.board, radix: 16)
  let udid = model.chip == 0x8015 ? legacy : "0000\(chip)-00000000000000AB"
  let raw = Phone(entry: 1, vendor: 0x05ac, pid: 0x12a8, name: "iPhone", serial: udid)!
  expect(raw.canInspect && !raw.supported, "require model verification \(label)")
  expect(raw.udid == Phone.normalizedUDID(udid.uppercased().replacingOccurrences(of: "-", with: "")),
    "UDID normalization \(label)")
  expect((raw.identified(product: label, uniqueChipID: nil) == nil) == (model.chip == 0x8015),
    "opaque identifiers require UniqueChipID \(label)")
  let ios = raw.identified(product: label, uniqueChipID: 0xab)!
  expect(ios.supported && ios.model == model && ios.name == model.name, "product \(label)")
  expect(ios.stillAttached(to: [raw]) && !ios.stillAttached(to: [raw, raw]), "single phone \(label)")
  expect(ios.identified(product: label, uniqueChipID: 0xac) == nil, "ECID changed \(label)")
  let serial = "\(chip) BDID:\(board) ECID:ab"
  let start = sample(0x1281, 2, serial)
  let end = sample(0x1227, 3, serial)
  expect(start.sameDevice(as: ios) && start.mode == .recovery, "recovery \(label)")
  expect(end.sameDevice(as: ios) && end.mode == .dfu, "DFU \(label)")
  expect(!ios.stillAttached(to: [start]), "changed mode \(label)")
  var a = Attempt(start, 0)
  expect(a.tick(at: 5, phones: [start]).step == .both, "button cue \(label)")
  expect(a.tick(at: 7, phones: [start]).restart, "send restart \(label)")
  expect(a.tick(at: 9, phones: []).step == .lower, "release side \(label)")
  expect(a.tick(at: 12, phones: [end]).step == .done, "confirmed \(label)")
}
expect(IPhoneModel.find(product: "iPhone12,8")?.name == "iPhone SE (2020)", "SE 2")
expect(IPhoneModel.find(product: "iPhone14,6")?.name == "iPhone SE (2022)", "SE 3")
expect(IPhoneModel.find(chip: 0x8130, board: 0x04)?.name == "iPhone 15 Pro", "USB-C iPhone")
let old = Phone(entry: 2, vendor: 0x05ac, pid: 0x12a8, name: "iPhone", serial: legacy)!
for product in ["iPhone8,4", "iPhone9,3", "iPhone20,1", "iPad13,1", "iPhone13,99", ""] {
  expect(old.identified(product: product, uniqueChipID: 1) == nil, "reject unsupported \(product)")
}
expect(old.identified(product: "iPhone10,6", uniqueChipID: 0) == nil, "zero ECID")
expect(old.identified(product: "iPhone10,6", uniqueChipID: 12)?.identified(
  product: "iPhone10,6", uniqueChipID: nil) == nil, "legacy identity required again before reboot")
for pid: UInt16 in [0x1290, 0x12a8, 0x12ab, 0x12b0, 0x12bf] {
  let usb = Phone(entry: 1, vendor: 0x05ac, pid: pid, name: "iPhone", serial: attached.udid!)
  expect(usb?.canInspect == true, "normal phone USB product range")
}
expect(attached.identified(product: "iPhone14,5", uniqueChipID: 0x12) == nil, "wrong chip")
expect(normal.identified(product: "iPhone13,4", uniqueChipID: 0x12) == nil, "wrong board")
expect(!normal.stillAttached(to: [old]), "replaced phone")
for id in ["", String(repeating: "0", count: 40), "00008101-0000000000000000",
  "00008101-00000000000000xz", "0000810-10000000000000012", "0000FFFF0000000000000012"] {
  let invalid = Phone(entry: 1, vendor: 0x05ac, pid: 0x12a8, name: "iPhone", serial: id)!
  expect(!invalid.canInspect && !invalid.supported, "invalid or unknown ID")
}
let tablet = Phone(entry: 1, vendor: 0x05ac, pid: 0x12a8, name: "iPad", serial: attached.udid!)!
expect(!tablet.canInspect && !tablet.supported, "iPad in iOS")
for invalid in [
  "8010 BDID:08 ECID:12", "8101 BDID:04 ECID:12", "8110 BDID:04 ECID:12",
  "8160 BDID:06 ECID:12", "8140 BDID:64 ECID:12", "8101 BDID:0C ECID:0",
  "8101 BDID:0C ECID:12 ECID:13", "8101 BDID:0C BDID:0A ECID:12", "8101 ECID:12",
] {
  expect(!sample(0x1227, 4, invalid).supported, "reject unknown or ambiguous DFU identity")
  expect(!sample(0x1281, 4, invalid).supported, "reject unknown or ambiguous recovery identity")
}
for swapped in ["8101 BDID:0A ECID:12", "8110 BDID:0C ECID:12"] {
  var test = sent()
  let spoof = sample(0x1227, 5, swapped)
  expect(test.tick(at: 10, phones: [spoof]).step == .interrupted, "same ECID, wrong hardware")
}

// Validate every string in every language during a build, without a phone.
let resources = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let expected = Set(TextKey.allCases.map(\.rawValue))
for language in Language.allCases {
  let translations = try language.read(from: resources)
  expect(Set(translations.keys) == expected, "Keys in \(language.rawValue) differ from TextKey")
  for (key, value) in translations {
    expect(
      !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
      "Missing \(language.rawValue).\(key)")
  }
  expect(translations["dfuCode"]?.contains("0x1227") == true, "DFU product ID")
  expect(translations["about"]?.contains("DFU Assistent") == true, "Application name")
  expect(translations["connectBody"]?.contains("USB-C") == true, "USB-C cable")
  expect(!translations.values.contains { $0.contains("iPhone 12") }, "no fixed model in UI")
}
expect(Language.preferred(["nl-NL"]) == .nl, "Regional Dutch")
expect(Language.preferred(["it", "fr_CA"]) == .fr, "Secondary preference")
expect(Language.preferred(["pt", "es-MX"]) == .es, "Regional Spanish")
expect(Language.preferred(["de-AT"]) == .de, "Regional German")
expect(Language.preferred(["ja"]) == .en, "English fallback")
print("Passed \(count) checks across USB, timing and \(Language.allCases.count) languages.")
