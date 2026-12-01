import AppKit
import PDFKit

// Observes rendered PDFs through the macOS reader; never edits them.
let phrases = ["简体中文测试", "السلام عليكم", "한글 테스트"]
var valid = true
guard CommandLine.arguments.count == 5 else {
    fatalError("Pass unchanged and control PDFs in order: 10.8.0, then R8")
}
for (index, path) in CommandLine.arguments.dropFirst().enumerated() {
    let url = URL(fileURLWithPath: path)
    guard let document = PDFDocument(url: url), let page = document.page(at: 0), let body = page.string else {
        fatalError("Could not read " + path)
    }
    let control = index % 2 == 1
    let folded = body.precomposedStringWithCompatibilityMapping
    let scripts = phrases.map { folded.contains($0) }
    // Arabic glyph presence alone does not establish correct bidi or joining.
    let arabicGlyphs = body.unicodeScalars.filter { (0x0600...0x06ff).contains($0.value)
        || (0xfb50...0xfdff).contains($0.value) || (0xfe70...0xfefc).contains($0.value) }.count
    print("\(url.lastPathComponent): SC=\(scripts[0]) Arabic letters=\(arabicGlyphs) KR=\(scripts[2])")
    print(body)
    let bounds = page.bounds(for: .cropBox)
    let image = page.thumbnail(of: NSSize(width: bounds.width * 2, height: bounds.height * 2), for: .cropBox)
    if let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
        let png = bitmap.representation(using: .png, properties: [:]) {
        try png.write(to: url.deletingPathExtension().appendingPathExtension("png"))
    } else {
        fatalError("Could not rasterize " + path)
    }
    withExtendedLifetime(document) {}

    if control {
        valid = valid && scripts[0] && arabicGlyphs > 0 && scripts[2]
    } else {
        valid = valid && body.contains("START") && body.contains("FINISH")
            && !scripts[0] && arabicGlyphs == 0 && !scripts[2]
    }
}
if !valid {
    fputs("The observed output did not match the documented matrix. Inspect the PDFs.\n", stderr)
    exit(1)
}
