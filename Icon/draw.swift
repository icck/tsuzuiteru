import AppKit

let cells = [
    "............",
    "......hhh...",
    ".cc..h...h..",
    "d.c..ccccch.",
    ".dcc.ccccch.",
    "d..cccccch..",
    ".d...ccccc..",
    ".2..3.....2.",
    ".32.3.2.3.3.",
    ".3324323342.",
    ".4343434343.",
    "..ssssssss..",
]
let colors: [Character: Int] = [
    ".": 0x232B35, "1": 0xB5F2A0, "2": 0x7FDD6E, "3": 0x45BF55, "4": 0x2A9744, "s": 0x9A6A43,
    "c": 0xF2B84B, "h": 0xC98A2B, "d": 0x5BB8F5,
]

func color(_ hex: Int) -> NSColor {
    NSColor(
        srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}

func draw(pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    NSGraphicsContext.current!.cgContext.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)

    color(0x11171F).setFill()
    NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185).fill()
    for (row, line) in cells.enumerated() {
        for (column, cell) in line.enumerated() {
            color(colors[cell]!).setFill()
            let square = NSRect(x: 155 + column * 60, y: 815 - row * 60, width: 54, height: 54)
            NSBezierPath(roundedRect: square, xRadius: 12, yRadius: 12).fill()
        }
    }
    return bitmap.representation(using: .png, properties: [:])!
}

let folder = URL(filePath: CommandLine.arguments[1])
for size in [16, 32, 128, 256, 512] {
    try draw(pixels: size).write(to: folder.appending(path: "icon_\(size)x\(size).png"))
    try draw(pixels: size * 2).write(to: folder.appending(path: "icon_\(size)x\(size)@2x.png"))
}
