// ProductType identifies an iPhone in iOS. In recovery and DFU the same model
// is identified by the pair (CPID, BDID). Other Apple devices share chip IDs.
// Hardware IDs checked against libimobiledevice/libirecovery data/devices.txt
// at 4b50afb9963076a3218aec368ae9906f94345569.
struct IPhoneModel: Equatable {
  let product: String
  let chip: UInt64
  let board: UInt64
  let name: String
  var hasTopVolumeButtons: Bool { product == "iPhone19,4" }

  private init(_ product: String, _ chip: UInt64, _ board: UInt64, _ name: String) {
    self.product = product
    self.chip = chip
    self.board = board
    self.name = name
  }

  static let all = [
    IPhoneModel("iPhone10,1", 0x8015, 0x02, "iPhone 8"),
    IPhoneModel("iPhone10,2", 0x8015, 0x04, "iPhone 8 Plus"),
    IPhoneModel("iPhone10,3", 0x8015, 0x06, "iPhone X"),
    IPhoneModel("iPhone10,4", 0x8015, 0x0A, "iPhone 8"),
    IPhoneModel("iPhone10,5", 0x8015, 0x0C, "iPhone 8 Plus"),
    IPhoneModel("iPhone10,6", 0x8015, 0x0E, "iPhone X"),
    IPhoneModel("iPhone11,2", 0x8020, 0x0E, "iPhone XS"),
    IPhoneModel("iPhone11,4", 0x8020, 0x0A, "iPhone XS Max"),
    IPhoneModel("iPhone11,6", 0x8020, 0x1A, "iPhone XS Max"),
    IPhoneModel("iPhone11,8", 0x8020, 0x0C, "iPhone XR"),
    IPhoneModel("iPhone12,1", 0x8030, 0x04, "iPhone 11"),
    IPhoneModel("iPhone12,3", 0x8030, 0x06, "iPhone 11 Pro"),
    IPhoneModel("iPhone12,5", 0x8030, 0x02, "iPhone 11 Pro Max"),
    IPhoneModel("iPhone12,8", 0x8030, 0x10, "iPhone SE (2020)"),
    IPhoneModel("iPhone13,1", 0x8101, 0x0A, "iPhone 12 mini"),
    IPhoneModel("iPhone13,2", 0x8101, 0x0C, "iPhone 12"),
    IPhoneModel("iPhone13,3", 0x8101, 0x0E, "iPhone 12 Pro"),
    IPhoneModel("iPhone13,4", 0x8101, 0x08, "iPhone 12 Pro Max"),
    IPhoneModel("iPhone14,2", 0x8110, 0x0C, "iPhone 13 Pro"),
    IPhoneModel("iPhone14,3", 0x8110, 0x0E, "iPhone 13 Pro Max"),
    IPhoneModel("iPhone14,4", 0x8110, 0x08, "iPhone 13 mini"),
    IPhoneModel("iPhone14,5", 0x8110, 0x0A, "iPhone 13"),
    IPhoneModel("iPhone14,6", 0x8110, 0x10, "iPhone SE (2022)"),
    IPhoneModel("iPhone14,7", 0x8110, 0x18, "iPhone 14"),
    IPhoneModel("iPhone14,8", 0x8110, 0x1A, "iPhone 14 Plus"),
    IPhoneModel("iPhone15,2", 0x8120, 0x0C, "iPhone 14 Pro"),
    IPhoneModel("iPhone15,3", 0x8120, 0x0E, "iPhone 14 Pro Max"),
    IPhoneModel("iPhone15,4", 0x8120, 0x08, "iPhone 15"),
    IPhoneModel("iPhone15,5", 0x8120, 0x0A, "iPhone 15 Plus"),
    IPhoneModel("iPhone16,1", 0x8130, 0x04, "iPhone 15 Pro"),
    IPhoneModel("iPhone16,2", 0x8130, 0x06, "iPhone 15 Pro Max"),
    IPhoneModel("iPhone17,1", 0x8140, 0x0C, "iPhone 16 Pro"),
    IPhoneModel("iPhone17,2", 0x8140, 0x0E, "iPhone 16 Pro Max"),
    IPhoneModel("iPhone17,3", 0x8140, 0x08, "iPhone 16"),
    IPhoneModel("iPhone17,4", 0x8140, 0x0A, "iPhone 16 Plus"),
    IPhoneModel("iPhone17,5", 0x8140, 0x04, "iPhone 16e"),
    IPhoneModel("iPhone18,1", 0x8150, 0x0C, "iPhone 17 Pro"),
    IPhoneModel("iPhone18,2", 0x8150, 0x0E, "iPhone 17 Pro Max"),
    IPhoneModel("iPhone18,3", 0x8150, 0x08, "iPhone 17"),
    IPhoneModel("iPhone18,4", 0x8150, 0x0A, "iPhone Air"),
    IPhoneModel("iPhone18,5", 0x8150, 0x16, "iPhone 17e"),
    IPhoneModel("iPhone19,2", 0x8160, 0x0A, "iPhone 18 Pro"),
    IPhoneModel("iPhone19,3", 0x8160, 0x0C, "iPhone 18 Pro Max"),
    IPhoneModel("iPhone19,7", 0x8160, 0x12, "iPhone 18 Pro Max"),
    IPhoneModel("iPhone19,4", 0x8160, 0x0E, "iPhone Duo"),
  ]

  static func find(chip: UInt64?, board: UInt64?) -> IPhoneModel? {
    all.first { $0.chip == chip && $0.board == board }
  }

  static func find(product: String) -> IPhoneModel? {
    all.first { $0.product == product }
  }
}
