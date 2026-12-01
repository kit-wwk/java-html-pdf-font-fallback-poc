# OpenHTMLtoPDF without rewriting templates

OpenHTMLtoPDF 1.2.1 passed the mixed-script **visual** test when ICU bidi was enabled in Java. Both runs consume the [same unchanged XHTML](../src/main/resources/sample.xhtml) and four Noto fonts as the [Flying Saucer version matrix](native-version-matrix.md). No spans, CSS edits, Chromium, or PDF post-processing. PDFBox 3.0.8 is OpenHTMLtoPDF's internal PDF engine, not a separate step. The RTL module uses ICU4J 77.1.

| Engine/configuration | Same-element glyph fallback | Arabic visual rendering | Arabic extraction with digits |
| --- | --- | --- | --- |
| Flying Saucer 10.8.0 | FAIL: drops all three non-Latin scripts | FAIL: omitted | FAIL: omitted |
| OpenHTMLtoPDF default | PASS: all scripts present | FAIL: not correctly shaped/reordered | FAIL |
| OpenHTMLtoPDF with ICU bidi splitter and reorderer; default direction LTR | PASS: all scripts present | PASS on both short fixture rows: joined RTL text, `123` in digit order | FAIL in macOS PDFKit: first Arabic phrase recoverable after compatibility normalization, but mixed second row extracted in fragments and not in logical order |

[Default PDF](openhtml-evidence/01-openhtmltopdf-default.pdf) · [ICU PDF](openhtml-evidence/02-openhtmltopdf-icu.pdf) · [ICU visual evidence](openhtml-evidence/02-openhtmltopdf-icu.png) · [PDFKit extract](openhtml-evidence/results.txt)

## Reproduce

JDK 21, Maven, and the same prepared fonts as before:

```sh
./scripts/prepare-fonts.sh
./scripts/openhtml-matrix.sh
# Optional read-only check and raster preview on macOS:
swift scripts/verify-openhtml.swift target/openhtml-matrix/{01-openhtmltopdf-default,02-openhtmltopdf-icu}.pdf
```

Mac mini ARM64, macOS 26.2, OpenJDK 21.0.12.1: both renders and the read-only verifier passed the documented expectations, including the expected extraction failure. Both PDFs were reviewed visually. The renderer warned that font cmap format 14 is ignored; Unicode variation-selector fidelity was not tested. Actual production template fidelity, pagination, headers/footers, multi-line RTL, throughput, and other PDF reader extraction are untested. Compare representative existing PDFs before changing the default engine.
