import AppKit

let art = NSImage(contentsOfFile: "Icon/art.png")!
let background = NSRect(x: 20, y: art.size.height / 2, width: 20, height: 20)

func draw(pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: bitmap)!
    context.imageInterpolation = .high
    context.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)
    NSGraphicsContext.current = context

    let frame = NSRect(x: 100, y: 100, width: 824, height: 824)
    NSBezierPath(roundedRect: frame, xRadius: 185, yRadius: 185).addClip()
    art.draw(in: frame, from: background, operation: .copy, fraction: 1)
    art.draw(in: frame.insetBy(dx: 30, dy: 30))
    return bitmap.representation(using: .png, properties: [:])!
}

let folder = URL(filePath: CommandLine.arguments[1])
for size in [16, 32, 128, 256, 512] {
    try draw(pixels: size).write(to: folder.appending(path: "icon_\(size)x\(size).png"))
    try draw(pixels: size * 2).write(to: folder.appending(path: "icon_\(size)x\(size)@2x.png"))
}
