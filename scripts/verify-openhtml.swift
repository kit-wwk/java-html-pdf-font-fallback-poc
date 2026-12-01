import AppKit
import PDFKit

// Inspect immutable renderer outputs; don't post-process PDFs.
var passed = true
guard CommandLine.arguments.count == 3 else {
    fatalError("Pass output PDFs in order: default, then ICU")
}
for (index, name) in CommandLine.arguments.dropFirst().enumerated() {
    let url = URL(fileURLWithPath: name)
    guard let document = PDFDocument(url: url), document.pageCount == 1,
          let page = document.page(at: 0), let body = page.string else {
        fatalError("Expected one readable page: " + name)
    }
    let text = body.precomposedStringWithCompatibilityMapping
    let cjk = ["简体中文测试", "欢迎", "한글 테스트", "한국어"].allSatisfy { text.contains($0) }
    let firstPhrase = text.contains("السلام عليكم")
    let secondPhrase = text.contains("باللغة 123 العربية")
    let latin = ["START", "END", "ORDER", "FINISH", "123"].allSatisfy { text.contains($0) }
    let arabicGlyphs = text.unicodeScalars.filter { (0x0600...0x06ff).contains($0.value) }.count
    print("\(url.lastPathComponent): CJK=\(cjk) Arabic first phrase=\(firstPhrase) second phrase=\(secondPhrase) Arabic letters=\(arabicGlyphs) Latin and digits=\(latin)")
    print(body)
    let bounds = page.bounds(for: .cropBox)
    let image = page.thumbnail(of: NSSize(width: bounds.width * 2, height: bounds.height * 2), for: .cropBox)
    guard let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
        fatalError("Could not rasterize " + name)
    }
    try png.write(to: url.deletingPathExtension().appendingPathExtension("png"))
    withExtendedLifetime(document) {}
    // These are regression expectations for this macOS reader, not full text fidelity.
    let expectedExtraction = index == 0 ? !firstPhrase && !secondPhrase : firstPhrase && !secondPhrase
    passed = passed && cjk && latin && arabicGlyphs == 24 && expectedExtraction
}
if !passed {
    fputs("Text does not pass assertions. Inspect the images and extraction.\n", stderr)
    exit(1)
}
