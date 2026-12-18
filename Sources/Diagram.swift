import SwiftUI

struct Diagram: View {
  let stage: Stage
  let mode: Mode?
  let seconds: Int
  let fraction: Double
  let demo: Bool
  let language: Language
  let topVolumeButtons: Bool
  private let mint = Color(red: 0.35, green: 0.97, blue: 0.8)
  private let ice = Color(red: 0.74, green: 0.84, blue: 1)
  private var both: Bool { stage == .guiding(.both) }
  private var lower: Bool { stage == .guiding(.lower) }
  private var count: Bool { stage == .guiding(.ready) || both || lower }
  private var success: Bool { mode == .dfu && stage == .monitoring }
  private var showKeys: Bool { count || (stage == .monitoring && mode == .recovery) }

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [
          Color(red: 0.08, green: 0.14, blue: 0.23), Color(red: 0.04, green: 0.08, blue: 0.15),
        ], startPoint: .topLeading, endPoint: .bottomTrailing)
      RadialGradient(
        colors: [mint.opacity(0.15), .clear], center: .center, startRadius: 10, endRadius: 200)
      ForEach([192, 248, 304, 360], id: \.self) { size in
        Circle().stroke(ice.opacity(0.085), lineWidth: 1).frame(
          width: CGFloat(size), height: CGFloat(size))
      }
      Group {
        Capsule().fill(ice.opacity(0.75)).frame(width: 5, height: 95).offset(y: 189)
        RoundedRectangle(cornerRadius: 3).fill(ice).frame(width: 15, height: 23).offset(y: 147)
        RoundedRectangle(cornerRadius: 2).fill(ice.opacity(0.85)).frame(width: 8, height: 11)
          .offset(y: 162)
      }
      let shell = RoundedRectangle(cornerRadius: 25, style: .continuous)
      shell.fill(Color(red: 0.04, green: 0.07, blue: 0.11))
        .overlay(
          shell.stroke(
            LinearGradient(
              colors: [.white, ice.opacity(0.55), .white.opacity(0.8), ice.opacity(0.75)],
              startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
        )
        .frame(width: 138, height: 273).shadow(color: .black.opacity(0.3), radius: 12, y: 8)
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .fill(
          LinearGradient(
            colors: [
              Color(red: 0.1, green: 0.2, blue: 0.29), Color(red: 0.05, green: 0.1, blue: 0.18),
            ], startPoint: .top, endPoint: .bottom)
        )
        .frame(width: 126, height: 261)
      UnevenRoundedRectangle(bottomLeadingRadius: 8, bottomTrailingRadius: 8).fill(
        Color(red: 0.04, green: 0.07, blue: 0.11)
      )
      .frame(width: 70, height: 10).offset(y: -126)
      Capsule().fill(.white.opacity(0.66)).frame(width: 43, height: 3).offset(y: 121)
      if topVolumeButtons {
        Capsule().fill(ice.opacity(0.7)).frame(width: 23, height: 3).offset(x: 24, y: -138)
        key(left: true, active: both || lower)
          .rotationEffect(.degrees(90)).offset(x: -46, y: -67)
      } else {
        Capsule().fill(ice.opacity(0.7)).frame(width: 3, height: 12).offset(x: -71, y: -84)
        Capsule().fill(ice.opacity(0.7)).frame(width: 3, height: 23).offset(x: -71, y: -54)
        key(left: true, active: both || lower)
      }
      key(left: false, active: both)
      if count {
        ZStack {
          Circle().stroke(.white.opacity(0.14), lineWidth: 5)
          Circle().trim(from: 0, to: fraction).stroke(
            both || lower ? mint : ice, style: StrokeStyle(lineWidth: 5, lineCap: .round)
          )
          .rotationEffect(.degrees(-90))
          Text("\(seconds)").font(.system(size: 46, weight: .semibold, design: .rounded))
            .monospacedDigit()
        }.frame(width: 96, height: 96)
      } else if success {
        VStack(spacing: 10) {
          Image(systemName: "checkmark.circle.fill").font(.system(size: 48)).foregroundStyle(mint)
          Text("DFU").font(.title2.weight(.bold))
        }
      } else if stage != .monitoring {
        Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 36, weight: .medium))
          .foregroundStyle(mint)
      } else if mode == .recovery {
        VStack(spacing: 12) {
          Image(systemName: "laptopcomputer").font(.system(size: 36))
          Image(systemName: "arrow.up").font(.title3)
          Image(systemName: "cable.connector").font(.title)
        }.foregroundStyle(ice)
      } else {
        ZStack {
          ForEach(0..<3) { i in
            Circle().stroke(mint.opacity(0.1 + Double(i) * 0.08), lineWidth: 1)
              .frame(width: 105 - CGFloat(i) * 16)
          }
          Image(systemName: mode == nil ? "cable.connector" : "power")
            .font(.system(size: 33, weight: .medium)).foregroundStyle(mode == nil ? ice : mint)
        }
      }
      if demo {
        VStack {
          Text(language.text(.demo)).font(.caption.bold()).tracking(1).padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.white.opacity(0.15), in: Capsule())
          Spacer()
        }.padding(.top, 11).offset(x: topVolumeButtons ? 61 : 0)
      }
    }
    .foregroundStyle(.white)
    .frame(width: 285, height: 375)
    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    .accessibilityHidden(true)
  }

  private func key(left: Bool, active: Bool) -> some View {
    let top = left && topVolumeButtons
    let color = active ? mint : ice.opacity(showKeys ? 0.85 : 0.6)
    return ZStack {
      Capsule().fill(color).frame(width: active ? 6 : 3.5, height: left ? 23 : 36)
        .shadow(color: active ? mint : .clear, radius: 7)
      if showKeys {
        Rectangle().fill(color).frame(width: 18, height: 1.6).offset(x: left ? -12 : 12)
        ZStack {
          Circle().fill(active ? mint : Color(red: 0.1, green: 0.19, blue: 0.29))
          Circle().stroke(color, lineWidth: 1.5)
          Image(systemName: left ? "minus" : (lower ? "arrow.right" : "power"))
            .rotationEffect(.degrees(top ? -90 : 0))
            .font(.system(size: 16, weight: .bold)).foregroundStyle(active ? Color.black : ice)
        }.frame(width: 32, height: 32).offset(x: left ? (top ? -27 : -37) : 37)
      }
    }.offset(x: left ? -71 : 71, y: left ? -22 : -37)
  }
}
