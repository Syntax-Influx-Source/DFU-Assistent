import AppKit

let destination = URL(fileURLWithPath: CommandLine.arguments[1])
func color(_ n: Int) -> CGColor {
  CGColor(
    srgbRed: CGFloat((n >> 16) & 255) / 255, green: CGFloat((n >> 8) & 255) / 255,
    blue: CGFloat(n & 255) / 255, alpha: 1)
}
let space = CGColorSpaceCreateDeviceRGB()
func icon(_ pixels: Int) throws -> Data {
  let c = CGContext(
    data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0, space: space,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  c.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
  func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ radius: CGFloat) -> CGPath {
    CGPath(
      roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: radius,
      cornerHeight: radius, transform: nil)
  }
  func fill(_ shape: CGPath, _ rgb: Int) {
    c.setFillColor(color(rgb))
    c.addPath(shape)
    c.fillPath()
  }
  func gradient(_ shape: CGPath, _ top: Int, _ bottom: Int) {
    c.saveGState()
    c.addPath(shape)
    c.clip()
    let box = shape.boundingBox
    let g = CGGradient(
      colorsSpace: space, colors: [color(top), color(bottom)] as CFArray, locations: nil)!
    c.drawLinearGradient(
      g, start: CGPoint(x: box.minX, y: box.maxY), end: CGPoint(x: box.maxX, y: box.minY),
      options: [])
    c.restoreGState()
  }
  let background = rect(93, 93, 838, 838, 195)
  c.saveGState()
  c.setShadow(offset: CGSize(width: 0, height: -12), blur: 26, color: CGColor(gray: 0, alpha: 0.38))
  fill(background, 0x0C1731)
  c.restoreGState()
  gradient(background, 0x16465D, 0x071327)
  let mint = 0x68FFCE
  fill(rect(500, 95, 24, 124, 10), 0xBFE1F1)
  fill(rect(474, 147, 76, 80, 14), 0xF5FEFF)
  gradient(rect(311, 206, 402, 612, 87), 0xFFFFFF, 0x93CCD5)
  gradient(rect(341, 236, 342, 552, 62), 0x0D1D35, 0x102F43)
  fill(rect(443, 759, 138, 39, 19), 0xF3FDFD)
  fill(rect(450, 263, 124, 11, 6), 0xE2FFFF)
  fill(rect(279, 488, 20, 76, 10), mint)
  fill(rect(725, 520, 20, 107, 10), mint)
  c.setStrokeColor(color(mint))
  c.setLineWidth(32)
  c.setLineCap(.round)
  c.addArc(
    center: CGPoint(x: 512, y: 505), radius: 101, startAngle: .pi * 0.305, endAngle: .pi * 0.695,
    clockwise: true)
  c.strokePath()
  c.move(to: CGPoint(x: 512, y: 625))
  c.addLine(to: CGPoint(x: 512, y: 515))
  c.strokePath()
  return NSBitmapImageRep(cgImage: c.makeImage()!).representation(using: .png, properties: [:])!
}
// A macOS ICNS container with standard and Retina PNG representations.
func number(_ size: Int) -> Data {
  var bigEndian = UInt32(size).bigEndian
  return withUnsafeBytes(of: &bigEndian) { Data($0) }
}
func chunk(_ code: String, _ payload: Data) -> Data {
  Data(code.utf8) + number(8 + payload.count) + payload
}
var icons = Data()
for (type, size) in [
  ("icp4", 16), ("icp5", 32), ("ic07", 128), ("ic08", 256), ("ic09", 512),
  ("ic11", 32), ("ic12", 64), ("ic13", 256), ("ic14", 512), ("ic10", 1024),
] {
  icons.append(chunk(type, try icon(size)))
}
try chunk("icns", icons).write(to: destination, options: .atomic)
