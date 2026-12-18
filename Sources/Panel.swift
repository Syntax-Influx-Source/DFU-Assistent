import SwiftUI

private struct PrimaryButton: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .foregroundStyle(.white)
      .padding(.vertical, 7)
      .background(
        Capsule().fill(Color(red: 0.03, green: 0.4, blue: 0.38)).brightness(
          configuration.isPressed ? -0.08 : 0)
      )
      .contentShape(Capsule())
  }
}

struct Panel: View {
  @ObservedObject var app: Controller
  @Environment(\.colorScheme) var colors
  private var accent: Color { colors == .dark ? .mint : Color(red: 0.01, green: 0.4, blue: 0.38) }
  private var status: String {
    if app.devices.count > 1 { return t(.multiple) }
    if app.inspecting { return t(.checking) }
    if app.phone != nil { return app.mode?.title ?? t(.unknown) }
    return app.busy && !app.practice ? t(.waiting) : t(.disconnected)
  }
  private var statusColor: Color {
    switch app.mode {
    case .ios: .blue
    case .recovery: .orange
    case .dfu: .green
    default: .secondary
    }
  }

  var body: some View {
    VStack(spacing: 0) {
      HStack(spacing: 10) {
        Image(systemName: "iphone").font(.system(size: 20, weight: .medium))
        Text(app.phone?.name ?? "iPhone").font(.system(size: 17, weight: .semibold))
        if let p = app.phone {
          Text("USB  ·  \(p.productCode)").font(.system(.caption, design: .monospaced))
            .foregroundStyle(.secondary)
        }
        Spacer()
        HStack(spacing: 7) {
          Circle().fill(statusColor).frame(width: 8, height: 8)
          Text(status).font(.system(size: 13, weight: .medium))
        }.padding(.horizontal, 13).padding(.vertical, 7).background(
          statusColor.opacity(0.1), in: Capsule())
      }.padding(.horizontal, 28).padding(.vertical, 17)
      Divider()
      HStack(alignment: .center, spacing: 34) {
        Diagram(
          stage: app.stage, mode: app.mode, seconds: app.seconds, fraction: app.fraction,
          demo: app.practice, language: app.language, topVolumeButtons: app.topVolumeButtons)
        VStack(alignment: .leading, spacing: 14) {
          if app.stage == .monitoring { idle } else { running }
        }.frame(width: 420, height: 399, alignment: .leading)
      }.padding(.vertical, 24)
      Divider()
      HStack(spacing: 18) {
        Button {
          app.showEvents = true
        } label: {
          Label(t(.log), systemImage: "list.bullet.rectangle")
        }
        .popover(isPresented: $app.showEvents, arrowEdge: .bottom) { history }
        Button {
          app.showHelp = true
        } label: {
          Label(t(.help), systemImage: "questionmark.circle")
        }
        .popover(isPresented: $app.showHelp, arrowEdge: .bottom) { help }
        Menu {
          Picker(t(.language), selection: $app.language) {
            ForEach(Language.allCases, id: \.self) { lang in
              Text(lang.name).tag(lang)
            }
          }.pickerStyle(.inline)
        } label: {
          Label(app.language.name, systemImage: "globe")
        }.menuStyle(.borderlessButton).fixedSize().help(t(.language))
        Spacer()
        if !app.busy && !app.inspecting && app.mode != .dfu {
          Button(action: app.rehearse) { Label(t(.preview), systemImage: "play.circle") }
            .help(t(.previewTip))
        }
        Toggle(t(.sound), isOn: $app.sound).toggleStyle(.switch).controlSize(.small)
      }.buttonStyle(.plain).padding(.horizontal, 28).frame(height: 55)
    }
    .frame(width: 795)
    .background(Color(nsColor: .windowBackgroundColor))
    .environment(\.locale, Locale(identifier: app.language.rawValue))
  }

  private func heading(_ step: String, _ title: String, _ explanation: String) -> some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(step.uppercased()).font(.system(size: 11, weight: .bold)).tracking(1.4).foregroundStyle(
        accent)
      Text(title).font(.system(size: 28, weight: .bold, design: .rounded)).lineLimit(2)
        .minimumScaleFactor(0.82).fixedSize(horizontal: false, vertical: true)
      Text(explanation).font(.system(size: 15)).lineSpacing(3).foregroundStyle(
        .primary.opacity(0.75)
      ).fixedSize(horizontal: false, vertical: true)
    }
  }

  private func row(_ symbol: String, _ text: String) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 10) {
      Image(systemName: symbol).foregroundStyle(accent).frame(width: 18)
      Text(text).font(.system(size: 14)).fixedSize(horizontal: false, vertical: true).lineSpacing(2)
    }
  }

  private func action(_ label: String, _ symbol: String, _ fn: @escaping () -> Void) -> some View {
    Button(action: fn) {
      Label(label, systemImage: symbol)
        .font(.system(size: 15, weight: .semibold))
        .frame(maxWidth: .infinity).padding(.vertical, 6)
    }.buttonStyle(PrimaryButton())
  }

  @ViewBuilder private var note: some View {
    if let msg = app.message {
      HStack(alignment: .firstTextBaseline, spacing: 7) {
        Image(systemName: "info.circle").foregroundStyle(accent)
        Text(msg.text).font(.system(size: 13, weight: .medium)).fixedSize(
          horizontal: false, vertical: true)
      }.padding(11).frame(maxWidth: .infinity, alignment: .leading).background(
        accent.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
    }
  }

  @ViewBuilder private var idle: some View {
    switch app.mode {
    case .ios:
      heading(t(.stepOne), t(.firstTitle), t(.firstBody))
      if app.message == nil {
        VStack(alignment: .leading, spacing: 11) {
          row("hand.tap", t(.buttonsNote))
          row("checkmark.shield", t(.noErase))
        }.padding(.vertical, 6)
      } else {
        note
      }
      action(t(.enterRecovery), "arrow.clockwise", app.enter)
    case .recovery:
      heading(t(.stepTwo), t(.readyTitle), t(.readyBody))
      if app.message == nil {
        VStack(alignment: .leading, spacing: 10) {
          row("timer", t(.readyTimer))
          row("minus.circle", t(.readyRelease))
        }
      } else {
        note
      }
      action(t(.countdown), "timer") { app.prepare() }
      Button(t(.normalRestart)) { app.prepare(normal: true) }.buttonStyle(.link).frame(
        maxWidth: .infinity)
    case .dfu:
      heading(t(.verified), t(.successTitle), t(.successBody))
      row("checkmark.circle", t(.dfuCode))
      row("exclamationmark.triangle", t(.eraseWarning))
      Button(t(.exitQuestion)) { app.showHelp = true }.buttonStyle(.link)
    case nil:
      if app.devices.count > 1 {
        heading(t(.check), t(.multiple), t(.multipleBody))
      } else if app.inspecting {
        heading(t(.check), t(.checking), t(.stayConnected))
        ProgressView().controlSize(.small)
      } else if app.phone != nil {
        heading(t(.check), t(.checkDevice), t(.checkDeviceBody))
      } else {
        heading(t(.check), t(.connectTitle), t(.connectBody))
        row("cable.connector", t(.cable))
      }
      note
      if !app.inspecting && app.phone?.canInspect == true && app.message?.key != .unsupported {
        action(t(.retryCheck), "arrow.clockwise", app.inspect)
      }
    }
  }

  @ViewBuilder private var running: some View {
    switch app.stage {
    case .entering:
      heading(t(.stepOne), t(.waitingTitle), t(.waitingBody))
      row("macwindow", t(.finderCancel))
      ProgressView().controlSize(.small)
    case .preparing, .returning:
      heading(
        t(.recovery), app.stage == .returning ? t(.starting) : t(.checking), t(.stayConnected))
      ProgressView().controlSize(.small)
    case .guiding(let step):
      let prefix = app.practice ? t(.watch) : t(.stepTwo)
      switch step {
      case .ready where app.practice: heading(prefix, t(.watchTitle), t(.watchBody))
      case .ready: heading(prefix, t(.handsOff), t(app.topVolumeButtons ? .positionTop : .position))
      case .both: heading(prefix, t(.holdBoth), t(.holdBothBody))
      case .lower: heading(prefix, t(.releaseSide), t(.releaseSideBody))
      default: heading(t(.check), t(.releaseAll), t(.checkingMode))
      }
      if app.practice {
        row("eye", t(.demoOnly))
      } else if step == .both || step == .lower {
        row("exclamationmark.circle", t(.sos))
      }
    case .monitoring: EmptyView()
    }
    Button(app.practice ? t(.stopPreview) : t(.stop), action: app.stop)
      .controlSize(.large).keyboardShortcut(.cancelAction)
  }

  private var history: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(t(.log)).font(.headline)
      ScrollView {
        VStack(alignment: .leading, spacing: 10) {
          ForEach(app.events) { e in
            HStack(alignment: .firstTextBaseline, spacing: 12) {
              Text(e.time, format: .dateTime.hour().minute().second()).monospacedDigit()
                .foregroundStyle(.secondary)
              Text(e.title()).fixedSize(horizontal: false, vertical: true)
            }
          }
        }.frame(maxWidth: .infinity, alignment: .leading)
      }.frame(height: 190)
      Text(t(.memory)).font(.caption).foregroundStyle(.secondary)
    }.padding(20).frame(width: 405)
  }
  private var help: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(t(.why)).font(.headline)
      Text(t(.whyBody))
      Text(t(.retries)).font(.headline)
      Text(t(.retryAdvice))
      Text(t(.exitModes)).font(.headline)
      Text(t(.exitBody))
    }.lineSpacing(2).fixedSize(horizontal: false, vertical: true).padding(20).frame(width: 410)
  }
}
