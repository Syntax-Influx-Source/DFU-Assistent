import AppKit
import SwiftUI

enum Stage: Equatable {
  case monitoring, entering, preparing
  case guiding(Attempt.Step)
  case returning
}

struct Event: Identifiable {
  let id = UUID()
  let time = Date()
  let title: () -> String
}

@MainActor final class Controller: ObservableObject {
  @Published var devices: [Phone] = []
  @Published var stage: Stage = .monitoring
  @Published var seconds: Int = 0
  @Published var fraction: Double = 1
  @Published var message: Notice?
  @Published var events: [Event] = []
  @Published var language = Language.current {
    didSet {
      Language.current = language
      onLanguageChange?()
    }
  }
  var onLanguageChange: (() -> Void)?
  @Published var sound = true
  @Published var showEvents = false
  @Published var showHelp = false
  @Published var practice = false
  @Published private(set) var inspecting = false
  private var lastUSB: [Phone] = []
  private var target: Phone?
  private var attempt: Attempt?
  private var link: Mobile.Recovery?
  private var job = Request()
  private var deadline: TimeInterval = 0
  private var nextScan: TimeInterval = 0
  private var timer: Timer?
  private var activity: NSObjectProtocol?
  private var soundBank: [String: NSSound] = [:]
  private var previous: Attempt.Step?
  private let queue = DispatchQueue(label: "local.dfuassistent.usb", qos: .userInitiated)
  weak var window: NSWindow?

  var phone: Phone? { devices.count == 1 ? devices.first : nil }
  var mode: Mode? {
    guard let phone, phone.supported else { return nil }
    // A replacement phone in DFU must not look like a successful attempt.
    if phone.mode == .dfu && message?.key == .changed { return nil }
    return phone.mode
  }
  var topVolumeButtons: Bool {
    (target ?? phone)?.model?.hasTopVolumeButtons == true
  }
  var busy: Bool { stage != .monitoring }
  var now: TimeInterval { ProcessInfo.processInfo.systemUptime }

  func begin(window: NSWindow) {
    self.window = window
    for sound in ["Pop", "Glass", "Ping", "Hero", "Basso"] {
      soundBank[sound] = NSSound(named: NSSound.Name(sound))
    }
    checkUSB()
    if devices.isEmpty { log(t(.noPhone)) }
    let ticker = Timer(timeInterval: 0.04, repeats: true) { [weak self] _ in
      MainActor.assumeIsolated { self?.tick() }
    }
    ticker.tolerance = 0.006
    RunLoop.main.add(ticker, forMode: .common)
    timer = ticker
  }

  private func log(_ text: @escaping @autoclosure () -> String) {
    events.insert(Event(title: text), at: 0)
    if events.count > 30 { events.removeLast() }
  }

  private func play(_ name: String) {
    guard sound, let note = soundBank[name] else { return }
    note.stop()
    note.play()
  }

  private func checkUSB() {
    let new = Phone.connected()
    guard new != lastUSB else { return }
    lastUSB = new
    inspecting = false
    devices = new
    if !busy && (phone != nil || devices.count > 1) { message = nil }
    if let p = phone {
      let name = p.isPhone ? p.name : nil
      let mode = p.mode
      let productCode = p.productCode
      log("\(name ?? t(.device)) · \(mode.title) · \(productCode)")
      if p.canInspect && !practice { inspect() }
    } else {
      let key: TextKey = new.isEmpty ? .lost : .foundSeveral
      log(t(key))
    }
  }

  // Resolve normal-mode devices off the UI thread on attachment.
  // Do not enable a restart until the USB and MobileDevice identities agree.
  func inspect() { inspect(retry: true) }

  private func inspect(retry: Bool) {
    guard !inspecting, let raw = phone, raw.canInspect, !raw.supported else { return }
    inspecting = true
    if !busy { message = nil }
    queue.async { [weak self] in
      let result = Result { try Mobile.inspect(raw) }
      DispatchQueue.main.async {
        guard let self, self.devices == [raw] else { return }
        // The USB service can appear before MobileDevice is ready.
        if retry, case .failure(let error) = result,
          [.trust, .checkFinder].contains(LinkError.notice(for: error).key) {
          DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, self.devices == [raw] else { return }
            self.inspecting = false
            self.inspect(retry: false)
          }
          return
        }
        self.inspecting = false
        switch result {
        case .success(let info):
          self.devices = [info.phone]
          let name = info.phone.name
          self.log("\(name) · \(t(.ios))")
        case .failure(let error):
          let notice = LinkError.notice(for: error)
          if self.busy { self.finish(notice) }
          else { self.message = notice }
        }
      }
    }
  }

  private func start(_ p: Phone, _ new: Stage) {
    job = Request()
    target = p
    message = nil
    stage = new
    deadline = now + 45
    activity = ProcessInfo.processInfo.beginActivity(
      options: [.userInitiated, .idleDisplaySleepDisabled], reason: t(.tracking))
  }

  private func finish(_ note: Notice? = nil) {
    job.cancel()
    job = Request()
    target = nil
    attempt = nil
    link = nil
    previous = nil
    let wasPreview = practice
    practice = false
    stage = .monitoring
    message = note
    window?.level = .normal
    if let activity { ProcessInfo.processInfo.endActivity(activity) }
    activity = nil
    if let note { log(note.text) }
    if wasPreview { inspect() }
  }

  func stop() {
    if practice {
      finish(Notice(.demoFinished))
      return
    }
    let issued = attempt?.started == true || stage == .entering || stage == .returning
    finish(Notice(issued ? .stoppedSent : .stopped))
  }

  func enter() {
    guard !busy, let p = phone, mode == .ios else { return }
    start(p, .entering)
    log(t(.requested))
    let token = job
    queue.async { [weak self] in
      do { try Mobile.enterRecovery(p, token) } catch {
        let reason = LinkError.notice(for: error)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
          guard let self, self.job === token else { return }
          self.checkUSB()
          if self.phone == p { self.finish(reason) }
        }
      }
    }
  }

  func prepare(normal: Bool = false) {
    guard !busy, let p = phone, mode == .recovery else { return }
    start(p, .preparing)
    log(t(.checkingRecovery))
    let token = job
    queue.async { [weak self] in
      let result = Result { try Mobile.Recovery(p, token) }
      DispatchQueue.main.async {
        guard let self, self.job === token else { return }
        self.checkUSB()
        guard self.phone == p else {
          self.finish(LinkError.changed.notice)
          return
        }
        switch result {
        case .failure(let e): self.finish(LinkError.notice(for: e))
        case .success(let connection):
          self.link = connection
          if normal {
            self.stage = .returning
            self.deadline = self.now + 65
            self.restart(connection)
          } else {
            self.guide(p)
          }
        }
      }
    }
  }

  func rehearse() {
    let demo = phone?.model ?? IPhoneModel.all[0]
    guard !busy, !inspecting, mode != .dfu,
      let sample = Phone(
        entry: 0, vendor: 0x05ac, pid: 0x1281, name: "",
        serial: String(format: "CPID:%llX BDID:%llX ECID:1", demo.chip, demo.board))
    else { return }
    start(sample, .preparing)
    practice = true
    guide(sample)
  }

  private func guide(_ p: Phone) {
    window?.level = .floating
    window?.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    attempt = Attempt(p, now)
    let demo = practice
    log(demo ? t(.demoStarted) : t(.started))
    tick()
  }

  private func restart(_ connection: Mobile.Recovery) {
    let token = job
    log(t(.restartRequested))
    queue.async { [weak self] in
      do { try connection.restart(token) } catch {
        let reason = LinkError.notice(for: error)
        // A disconnected device may return an error despite rebooting.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
          guard let self, self.job === token else { return }
          self.checkUSB()
          if self.phone == self.target {
            self.play("Basso")
            self.finish(reason)
          }
        }
      }
    }
  }

  private func tick() {
    let time = now
    if time >= nextScan {
      checkUSB()
      nextScan = time + (busy ? 0.08 : 0.45)
    }
    guard let t = target else { return }
    if !practice {
      if inspecting {
        if stage == .returning {
          if time > deadline { finish(Notice(.noBoot)) }
          return
        }
        if case .guiding = stage, attempt?.started == true {
          // Tell the user to release the buttons immediately, even if the
          // returning phone has a legacy UDID and still needs verification.
          if stage != .guiding(.verifying) {
            stage = .guiding(.verifying)
            play("Pop")
          }
          if time > deadline { finish(Notice(.noDFU)) }
          return
        }
      }
      if devices.count > 1 || phone?.sameDevice(as: t) == false {
        finish(LinkError.changed.notice)
        return
      }
      if mode == .dfu {
        play("Hero")
        finish()
        return
      }
    }
    switch stage {
    case .monitoring: return
    case .entering:
      if mode == .recovery {
        play("Glass")
        finish()
      } else if time > deadline {
        finish(Notice(.noRecovery))
      }
    case .returning:
      if mode == .ios {
        finish(Notice(.booted))
      } else if time > deadline {
        finish(Notice(.noBoot))
      }
    case .preparing, .guiding:
      guard var current = attempt else {
        if time > deadline { finish(Notice(.noResponse)) }
        return
      }
      let input = practice ? (current.started ? [] : [t]) : devices
      let signal = current.tick(at: time, phones: input)
      attempt = current
      if signal.restart && !practice {
        guard let link else {
          finish(LinkError.changed.notice)
          return
        }
        restart(link)
      }
      if signal.step != previous {
        previous = signal.step
        stage = .guiding(signal.step)
        switch signal.step {
        case .ready: break
        case .both: play("Glass")
        case .lower: play("Ping")
        case .verifying:
          play("Pop")
          if practice {
            finish(Notice(.demoFinished))
            return
          }
        case .interrupted:
          play("Basso")
          finish(Notice(.interrupted))
          return
        case .failed:
          play("Basso")
          if mode == .ios {
            finish(Notice(.backIOS))
          } else if mode == .recovery {
            finish(Notice(.backRecovery))
          } else {
            finish(Notice(.noDFU))
          }
          return
        case .done:
          play("Hero")
          finish()
          return
        }
      }
      let next = Int(ceil(signal.left))
      if seconds != next {
        seconds = next
        if signal.step == .ready && next <= 3 { play("Pop") }
      }
      fraction = min(1, max(0, signal.left / signal.duration))
    }
  }
}
