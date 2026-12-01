import AppKit
import PDFKit

let rowPattern = try NSRegularExpression(pattern: #"ROW-(\d\d)(?!\d)"#)
let args = CommandLine.arguments.dropFirst()
guard !args.isEmpty else { fatalError("Pass one or more generated PDF paths") }

var checksPassed = true
for path in args {
    let url = URL(fileURLWithPath: path)
    guard let doc = PDFDocument(url: url), doc.pageCount > 0 else {
        fatalError("Invalid PDF: \(path)")
    }
    var rows: [Int] = []
    var extractedRows: [Int] = []
    var rowPage: [Int: Int] = [:]
    var intro: [Int] = []
    var tableStart: [Int] = []
    var breakControl: [Int] = []
    var end: [Int] = []
    var headersOK = true
    var chromeOK = true
    var mixedCJK = false
    var mixedArabicLetters = 0
    var mixedEnd = false

    print("\n\(url.lastPathComponent): \(doc.pageCount) pages")
    for i in 0..<doc.pageCount {
        guard let page = doc.page(at: i), let raw = page.string else {
            fatalError("Page has no readable text: \(path) #\(i + 1)")
        }
        let n = i + 1
        let text = raw.precomposedStringWithCompatibilityMapping
        let hit = rowPattern.matches(in: raw, range: NSRange(raw.startIndex..., in: raw))
        let textRows = hit.compactMap { match in
            Range(match.range(at: 1), in: raw).flatMap { Int(raw[$0]) }
        }

        func located(_ token: String) -> CGRect? {
            guard let range = raw.range(of: token) else { return nil }
            return page.selection(for: NSRange(range, in: raw))?.bounds(for: page)
        }

        let pageRows = textRows.sorted()
        extractedRows += textRows
        rows += pageRows
        pageRows.forEach { rowPage[$0] = n }

        let bounds = page.bounds(for: .cropBox)
        let tableHeader = located("PINNED-TABLE-HEADER")
        if pageRows.isEmpty {
            headersOK = headersOK && tableHeader == nil
        } else {
            let once = raw.components(separatedBy: "PINNED-TABLE-HEADER").count == 2
            headersOK = headersOK && once
        }
        let running = located("PINNED-REPORT-HEADER")
        let foot = located("PAGE-\(n)-OF-\(doc.pageCount)")
        chromeOK = chromeOK && (running?.midY ?? 0) > bounds.maxY - 60 && (foot?.midY ?? 999) < 55

        if raw.contains("INTRO-ONLY") { intro.append(n) }
        if raw.contains("TABLE-SECTION-START") { tableStart.append(n) }
        if raw.contains("BREAK-AFTER-CONTROL") { breakControl.append(n) }
        if raw.contains("END-SECTION") { end.append(n) }
        if pageRows.contains(12) {
            mixedCJK = text.components(separatedBy: "简体中文").count == 3
                && text.components(separatedBy: "한국어").count == 3
            mixedArabicLetters = text.unicodeScalars.filter { (0x0600...0x06ff).contains($0.value) }.count
            mixedEnd = raw.contains("END-MIXED")
        }
        print("  P\(n) rows=\(pageRows.first.map(String.init) ?? "-")–\(pageRows.last.map(String.init) ?? "-") tableHeader=\(tableHeader != nil) reportHeader=\(running != nil) footer=\(foot != nil)")
        let image = page.thumbnail(of: NSSize(width: bounds.width * 1.35, height: bounds.height * 1.35), for: .cropBox)
        guard let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
              let png = bitmap.representation(using: .png, properties: [:]) else {
            fatalError("Cannot rasterize \(path) #\(n)")
        }
        try png.write(to: url.deletingPathExtension().appendingPathExtension("page-\(n).png"))
    }
    let pageBreaks = intro == [1] && tableStart == [2] && rowPage[1] == 2
        && breakControl == [doc.pageCount - 1] && end == [doc.pageCount]
        && rowPage[38] == doc.pageCount - 2
    let allRows = rows == Array(1...38)
    let keepPair = rowPage[20] != nil && rowPage[20] == rowPage[21]
    print("  anchors intro=\(intro) tableStart=\(tableStart) breakAfterControl=\(breakControl) end=\(end)")
    print("  breaks=\(pageBreaks) rowIDsExactlyOnceAndCorrectPageSequence=\(allRows) PDFKitExtractionOrder=\(extractedRows == Array(1...38)) tableHeaderOnEveryTablePage=\(headersOK) pageHeaderAndFooter=\(chromeOK) pairSamePage=\(keepPair) mixedRowEndFound=\(mixedEnd) mixedCJK=\(mixedCJK) extractedArabicLetters=\(mixedArabicLetters)")
    let cjkExpected = url.lastPathComponent.contains("openhtmltopdf")
    checksPassed = checksPassed && pageBreaks && allRows && headersOK == cjkExpected && chromeOK && keepPair
        && (mixedEnd == !url.lastPathComponent.contains("default")) && mixedCJK == cjkExpected && (mixedArabicLetters > 0) == cjkExpected
}
if !checksPassed { exit(1) }
