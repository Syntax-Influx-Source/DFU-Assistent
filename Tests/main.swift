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
let normal = Phone(
  entry: 1, vendor: 0x05ac, pid: 0x12A8, name: "iPhone", serial: "00008101-0000000000000012")!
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
}
expect(Language.preferred(["nl-NL"]) == .nl, "Regional Dutch")
expect(Language.preferred(["it", "fr_CA"]) == .fr, "Secondary preference")
expect(Language.preferred(["pt", "es-MX"]) == .es, "Regional Spanish")
expect(Language.preferred(["de-AT"]) == .de, "Regional German")
expect(Language.preferred(["ja"]) == .en, "English fallback")
print("Passed \(count) checks across USB, timing and \(Language.allCases.count) languages.")
