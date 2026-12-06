// Draws the staging app's icon: the store icon with a "STAGING" band along
// the bottom and the app version on a ribbon across the top-right corner, the
// way the Baige dev builds are badged. Runs on any Mac, nothing to install.
//
// Run after changing the store icon or the version in pubspec.yaml:
//   swift tool/stg_icon.swift
//   fvm dart run flutter_launcher_icons -f flutter_launcher_icons-staging.yaml
import AppKit
import CoreGraphics
import Foundation

let label = "STAGING"
let band = CGColor(red: 0, green: 0, blue: 0, alpha: 0.88)

func pubspecVersion() -> String {
  let text = try! String(contentsOfFile: "pubspec.yaml", encoding: .utf8)
  let line = text.split(separator: "\n").first { $0.hasPrefix("version:") }!
  let value = line.split(separator: ":")[1].trimmingCharacters(in: .whitespaces)
  return String(value.split(separator: "+")[0])
}

func drawText(_ text: String, in ctx: CGContext, centre: CGPoint, height: CGFloat) {
  let font = NSFont.systemFont(ofSize: height, weight: .heavy)
  let attrs: [NSAttributedString.Key: Any] = [
    .font: font,
    .foregroundColor: NSColor.white,
    .kern: height * 0.06,
  ]
  let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attrs))
  let bounds = CTLineGetBoundsWithOptions(line, .useOpticalBounds)
  ctx.textPosition = CGPoint(
    x: centre.x - bounds.width / 2 - bounds.minX,
    y: centre.y - bounds.height / 2 - bounds.minY)
  CTLineDraw(line, ctx)
}

/// [inset] keeps the badge inside Android's adaptive-icon mask.
func badge(_ src: String, _ dst: String, version: String, inset: CGFloat = 0, opaque: Bool) {
  let url = URL(fileURLWithPath: src)
  let source = CGImageSourceCreateWithURL(url as CFURL, nil)!
  let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
  let size = CGFloat(image.width)
  let ctx = CGContext(
    data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
    space: CGColorSpace(name: CGColorSpace.sRGB)!,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  ctx.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))

  let pad = size * inset
  let area = CGRect(x: pad, y: pad, width: size - 2 * pad, height: size - 2 * pad)
  ctx.saveGState()
  ctx.clip(to: area)

  // Bottom band. CoreGraphics' origin is bottom-left.
  let bandH = area.height * 0.2
  ctx.setFillColor(band)
  ctx.fill(CGRect(x: area.minX, y: area.minY, width: area.width, height: bandH))
  drawText(label, in: ctx, centre: CGPoint(x: area.midX, y: area.minY + bandH / 2), height: bandH * 0.5)

  // Ribbon across the top-right corner.
  let ribbonH = area.height * 0.12
  let offset = area.width * 0.12  // distance from the corner along the diagonal
  ctx.saveGState()
  ctx.translateBy(x: area.maxX - offset, y: area.maxY - offset)
  ctx.rotate(by: -.pi / 4)
  ctx.setFillColor(band)
  ctx.fill(CGRect(x: -size, y: -ribbonH / 2, width: 2 * size, height: ribbonH))
  drawText(version, in: ctx, centre: .zero, height: ribbonH * 0.58)
  ctx.restoreGState()
  ctx.restoreGState()

  var out = ctx.makeImage()!
  if opaque {
    // App Store icons may not have an alpha channel.
    let flat = CGContext(
      data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpace(name: CGColorSpace.sRGB)!,
      bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    flat.draw(out, in: CGRect(x: 0, y: 0, width: size, height: size))
    out = flat.makeImage()!
  }
  let dest = CGImageDestinationCreateWithURL(
    URL(fileURLWithPath: dst) as CFURL, "public.png" as CFString, 1, nil)!
  CGImageDestinationAddImage(dest, out, nil)
  CGImageDestinationFinalize(dest)
}

let version = pubspecVersion()
badge("assets/icon/app_icon.png", "assets/icon/staging/app_icon.png", version: version, opaque: true)
badge(
  "assets/icon/app_icon_foreground.png", "assets/icon/staging/app_icon_foreground.png",
  version: version, inset: 0.17, opaque: false)
print("Badged icons written for \(version). Now run:")
print("  fvm dart run flutter_launcher_icons -f flutter_launcher_icons-staging.yaml")
