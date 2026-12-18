import Foundation

// Language changes also apply to messages that were logged earlier.
enum Language: String, CaseIterable {
  case nl, en, de, es, fr

  var name: String {
    switch self {
    case .nl: "Nederlands"
    case .en: "English"
    case .de: "Deutsch"
    case .es: "Español"
    case .fr: "Français"
    }
  }

  static func preferred(_ identifiers: [String]) -> Language {
    for identifier in identifiers {
      let code = identifier.lowercased().prefix { $0 != "-" && $0 != "_" }
      if let language = Language(rawValue: String(code)) { return language }
    }
    return .en
  }

  private static let defaultLanguage = preferred(Locale.preferredLanguages)
  static var current: Language {
    get {
      UserDefaults.standard.string(forKey: "interfaceLanguage").flatMap(Language.init(rawValue:))
        ?? defaultLanguage
    }
    set { UserDefaults.standard.set(newValue.rawValue, forKey: "interfaceLanguage") }
  }

  func read(from folder: URL) throws -> [String: String] {
    let url = folder.appendingPathComponent(rawValue + ".lproj/Localizable.strings")
    let data = try Data(contentsOf: url)
    guard
      let strings = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
        as? [String: String]
    else {
      throw CocoaError(.propertyListReadCorrupt)
    }
    return strings
  }

  private static let translations: [Language: [String: String]] = {
    guard let folder = Bundle.main.resourceURL else { return [:] }
    return Dictionary(
      uniqueKeysWithValues: allCases.map { ($0, (try? $0.read(from: folder)) ?? [:]) })
  }()

  func text(_ key: TextKey) -> String {
    Self.translations[self]?[key.rawValue] ?? Self.translations[.en]?[key.rawValue] ?? key.rawValue
  }
}

func t(_ key: TextKey) -> String { Language.current.text(key) }

struct Notice {
  let key: TextKey
  let detail: String
  init(_ key: TextKey, _ detail: String = "") {
    self.key = key
    self.detail = detail
  }
  var text: String { t(key) + detail }
}

enum TextKey: String, CaseIterable {
  case language, multiple, unknown, waiting, disconnected, ios
  case recovery, device, log, help, preview, previewTip
  case sound, stepOne, firstTitle, firstBody, buttonsNote, noErase
  case enterRecovery, stepTwo, readyTitle, readyBody, readyTimer, readyRelease
  case countdown, normalRestart, verified, successTitle, successBody, dfuCode
  case eraseWarning, exitQuestion, check, multipleBody, checkDevice, checkDeviceBody
  case connectTitle, connectBody, cable, waitingTitle, waitingBody, finderCancel
  case unsupported, retryCheck, positionTop
  case starting, checking, stayConnected, demo, watch, watchTitle
  case watchBody, handsOff, position, holdBoth, holdBothBody, releaseSide
  case releaseSideBody, releaseAll, checkingMode, demoOnly, sos, stopPreview
  case stop, memory, why, whyBody, retries, retryAdvice
  case exitModes, exitBody, noPhone, lost, foundSeveral, tracking
  case stoppedSent, stopped, requested, checkingRecovery, demoStarted, started
  case restartRequested, noRecovery, booted, noBoot, noResponse, demoFinished
  case interrupted, backIOS, backRecovery, noDFU, changed, cancelled
  case missingAPI, trust, checkFinder, refused, busy, autoFailed
  case restartFailed, about, hide, closeWindow, quit, usbOK
  case usbCount, paired, yes, no, license
}
