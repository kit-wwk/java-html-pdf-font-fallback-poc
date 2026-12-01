# Flying Saucer: mixed-script HTML-to-PDF POC

**Looking for native fallback without editing XHTML?** [See the 10.8.0 vs R8 version matrix](docs/native-version-matrix.md). Neither passed. The older visual workaround below is separate.
For a template-preserving alternative, see [OpenHTMLtoPDF with unchanged XHTML](docs/openhtml-comparison.md).


Reproduces a font fallback failure when one XHTML element contains Latin, Simplified Chinese, Arabic, and Korean. The baseline and workaround both use **Flying Saucer 10.2.0 with OpenPDF**. Rendering is Java-only; no browser, Chromium, or runtime font service. All content is synthetic.

| Baseline: one CSS font-family list | Workaround: one explicit font per inline run |
| --- | --- |
| [PDF](docs/evidence/01-flying-saucer-baseline.pdf) · [PNG](docs/evidence/01-flying-saucer-baseline.png) | [PDF](docs/evidence/02-flying-saucer-script-runs.pdf) · [PNG](docs/evidence/02-flying-saucer-script-runs.png) |

The baseline registers all four fonts, but a family list is not glyph-level fallback in this renderer: [its font resolver selects the first available match](https://github.com/flyingsaucerproject/flyingsaucer/blob/main/flying-saucer-pdf/src/main/java/org/xhtmlrenderer/pdf/ITextFontResolver.java). The workaround keeps the outer paragraph and original source unchanged. For the PDF copy, it emits explicit inline font runs and uses ICU4J to shape and visually reorder the two short Arabic runs. The candidate does not use OpenHTMLtoPDF.

## Run

Requirements: JDK 21, Maven, Bash, curl, and uv with Python available. Font preparation uses curl and FontTools to make regular static TrueType instances from pinned, publicly licensed Google Fonts; rendering itself uses only the prepared local TTFs. Fonts and their OFL texts are downloaded into ignored directories, not vendored.

```sh
./scripts/prepare-fonts.sh
mvn -B verify
mvn -B exec:java -Dexec.mainClass=example.pdf.RenderPdf
```

Default output: `target/evidence/`. The integration test generates and opens both PDFs, asserts baseline glyph loss, Chinese and Korean restoration, Arabic joining and order on the test strings, LTR digit order, and four embedded font subsets. It generates 144 DPI previews and extraction evidence. See [test record](docs/verification.md).

## Scope and production decision

This is a **visual workaround for two known single-line test rows**, not a drop-in HTML sanitiser or full bidi engine. It is safe only as a demonstration on this built-in XHTML fixture. The script-run classifier does not implement Unicode line breaking, grapheme-aware glyph fallback, inherited styles, or robust treatment of punctuation and nested inline markup. Arabic is rendered in visual order; the tested PDFBox extractor recovers both Arabic phrases but the paragraph's extracted reading order is not the HTML order. No guarantee is made for search, copy/paste, accessibility, or other PDF readers. The preview also shows line spacing can change with the mixed-font metrics.

For an existing service, first confirm its Java and Flying Saucer versions, then validate against a sanitised production-shaped fixture. If restricted to Flying Saucer, replace the fixture transformation with a DOM/text-run implementation plus layout regressions. If selectable text or arbitrary multi-line RTL is required, treat that as a separate acceptance gate before adopting this workaround. No claim about production compatibility.

- [Pagination comparison on unchanged XHTML](docs/pagination-comparison.md)
