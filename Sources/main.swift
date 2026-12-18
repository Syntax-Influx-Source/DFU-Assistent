import AppKit
import SwiftUI

@MainActor final class Delegate: NSObject, NSApplicationDelegate {
  var window: NSWindow!
  private var licenseWindow: NSWindow?
  let controller = Controller()

  @objc private func showLicense() {
    if licenseWindow == nil {
      guard let url = Bundle.main.url(forResource: "LICENSE", withExtension: "txt"),
        let text = try? String(contentsOf: url, encoding: .utf8)
      else {
        NSSound.beep()
        return
      }
      let paragraphs = text.trimmingCharacters(in: .newlines).components(separatedBy: "\n\n")
        .map { $0.replacingOccurrences(of: "\n", with: " ") }
      let content = ScrollView {
        Text(verbatim: paragraphs.joined(separator: "\n\n"))
          .font(.system(size: 14)).lineSpacing(3).textSelection(.enabled)
          .frame(maxWidth: .infinity, alignment: .leading).padding(24)
      }
      .frame(minWidth: 420, idealWidth: 560, minHeight: 300, idealHeight: 510)
      let panel = NSWindow(contentViewController: NSHostingController(rootView: content))
      panel.isReleasedWhenClosed = false
      panel.setContentSize(NSSize(width: 560, height: 520))
      panel.title = t(.license)
      panel.center()
      licenseWindow = panel
    }
    licenseWindow?.makeKeyAndOrderFront(nil)
  }

  private func installMenu() {
    licenseWindow?.title = t(.license)
    let bar = NSMenu()
    let main = NSMenuItem()
    bar.addItem(main)
    let menu = NSMenu(title: "DFU Assistent")
    main.submenu = menu
    menu.addItem(
      withTitle: t(.about), action: #selector(NSApplication.orderFrontStandardAboutPanel(_:)),
      keyEquivalent: "")
    menu.addItem(withTitle: t(.license), action: #selector(showLicense), keyEquivalent: "")
      .target = self
    menu.addItem(.separator())
    menu.addItem(withTitle: t(.hide), action: #selector(NSApplication.hide(_:)), keyEquivalent: "h")
    menu.addItem(
      withTitle: t(.closeWindow), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
    menu.addItem(
      withTitle: t(.quit), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    NSApp.mainMenu = bar
  }
  func applicationDidFinishLaunching(_ notification: Notification) {
    installMenu()
    controller.onLanguageChange = { [weak self] in self?.installMenu() }
    let host = NSHostingController(rootView: Panel(app: controller))
    window = NSWindow(contentViewController: host)
    window.title = "DFU Assistent"
    window.styleMask = [.titled, .closable, .miniaturizable]
    window.setContentSize(host.view.fittingSize)
    window.isReleasedWhenClosed = false
    window.center()
    controller.begin(window: window)
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

// This command-line option is strictly read-only. Actions require the GUI.
if CommandLine.arguments.contains("--controle") || CommandLine.arguments.contains("--check") {
  do {
    try Mobile.checkSupport()
    print(t(.usbOK))
    let devices = Phone.connected()
    print("\(t(.usbCount)) · \(devices.count)")
    if devices.count == 1, let p = devices.first {
      print("\(p.name) · \(p.mode.title) · \(p.productCode)")
      if p.mode == .ios && p.supported {
        let info = try Mobile.inspect(p)
        print("\(info.model) · \(t(.paired)) · \(info.paired ? t(.yes) : t(.no))")
      }
    }
    exit(0)
  } catch {
    print(error.localizedDescription)
    exit(1)
  }
}
MainActor.assumeIsolated {
  let app = NSApplication.shared
  let delegate = Delegate()
  app.delegate = delegate
  app.setActivationPolicy(.regular)
  withExtendedLifetime(delegate) { app.run() }
}
