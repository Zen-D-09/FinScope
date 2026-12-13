import AppKit

let img = NSImage(size: NSSize(width: 1024, height: 1024))
img.lockFocus()
NSColor(srgbRed: 0.055, green: 0.16, blue: 0.24, alpha: 1).setFill()
NSBezierPath(roundedRect: NSRect(x: 44, y: 44, width: 936, height: 936), xRadius: 215, yRadius: 215)
  .fill()
for (i, h) in [CGFloat(615), 760, 490].enumerated() {
  let x = CGFloat(240 + i * 200)
  let p = NSBezierPath()
  NSColor(srgbRed: 0.21, green: 0.83, blue: 0.72, alpha: 1).setFill()
  p.move(to: NSPoint(x: x, y: 268))
  p.line(to: NSPoint(x: x, y: h - 120))
  p.line(to: NSPoint(x: x + 140, y: h))
  p.line(to: NSPoint(x: x + 140, y: 268))
  p.close()
  p.fill()
}
img.unlockFocus()
try! NSBitmapImageRep(data: img.tiffRepresentation!)!.representation(using: .png, properties: [:])!
  .write(to: URL(fileURLWithPath: "logo.png"))
