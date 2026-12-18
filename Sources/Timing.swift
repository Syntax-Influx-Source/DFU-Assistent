import Foundation

// Times are measured against a monotonic clock, never by counting UI ticks.
struct Attempt {
  enum Step: Equatable {
    case ready, both, lower, verifying, done, failed, interrupted
  }
  struct Signal {
    var step: Step
    var left: Double = 0
    var duration: Double = 1
    var restart = false
  }
  let initial: Phone
  let start: TimeInterval
  private(set) var sent: TimeInterval?
  private(set) var detached = false
  var started: Bool { sent != nil }

  init(_ initial: Phone, _ start: TimeInterval) {
    self.initial = initial
    self.start = start
  }

  mutating func tick(at now: TimeInterval, phones: [Phone]) -> Signal {
    guard initial.supported, initial.mode == .recovery, phones.count <= 1 else {
      return Signal(step: .interrupted)
    }
    if let p = phones.first {
      guard p.ecid == initial.ecid, p.supported else { return Signal(step: .interrupted) }
      if p.mode == .dfu { return Signal(step: .done) }
      if p != initial || detached { return Signal(step: .failed) }
    } else {
      if sent == nil { return Signal(step: .interrupted) }
      detached = true
    }
    if let sent {
      let passed = now - sent
      if passed < 2 { return Signal(step: .both, left: 2 - passed, duration: 4) }
      if passed < 12 { return Signal(step: .lower, left: 12 - passed, duration: 10) }
      if passed < 32 { return Signal(step: .verifying) }
      return Signal(step: .failed)
    }
    let elapsed = now - start
    if elapsed < 5 { return Signal(step: .ready, left: 5 - elapsed, duration: 5) }
    if elapsed < 7 { return Signal(step: .both, left: 9 - elapsed, duration: 4) }
    // Never initiate a late or duplicate restart, e.g. after sleep.
    guard elapsed < 7.4, phones == [initial] else { return Signal(step: .interrupted) }
    sent = now
    return Signal(step: .both, left: 2, duration: 4, restart: true)
  }
}
