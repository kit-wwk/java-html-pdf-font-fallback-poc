# Native Flying Saucer: 10.8.0 vs R8

**Neither tested release implements the required glyph-level fallback:** the same untouched paragraph with a CSS font-family list loses its Simplified Chinese, Arabic, and Korean text in both PDFs. Upgrading to 10.8.0 alone is not a fix.

| Official artifact | Unchanged XHTML: mixed scripts in one element | Independent font registration control |
| --- | --- | --- |
| [flying-saucer-pdf 10.8.0](https://central.sonatype.com/artifact/org.xhtmlrenderer/flying-saucer-pdf/10.8.0), OpenPDF 3.0.5 | **FAIL**: [PDF](native-evidence/fs-10.8.0-unchanged.pdf) · [PNG](native-evidence/fs-10.8.0-unchanged.png) | [PDF](native-evidence/fs-10.8.0-control.pdf) |
| [core-renderer R8](https://central.sonatype.com/artifact/org.xhtmlrenderer/core-renderer/R8), iText 2.0.8 | **FAIL**: [PDF](native-evidence/fs-r8-unchanged.pdf) · [PNG](native-evidence/fs-r8-unchanged.png) | [PDF](native-evidence/fs-r8-control.pdf) |

Same [source XHTML](../src/main/resources/sample.xhtml) on both runs, byte-for-byte unchanged from the prior POC (`SHA-256 e970d9636f76f8ca4f89189d7cadb22aeaebda86ce311799f71f4bcfa9208ef6`). Both register identical Noto faces, with Identity-H and embedding. The controls live in a separate test document and deliberately select each font individually. All three scripts emitted glyphs there, proving the fonts are available; this does **not** demonstrate correct Arabic joining/RTL (the 10.8.0 control visibly does not join Arabic correctly). The unchanged outputs retained Latin and digits but not those scripts. This agrees with the [10.8.0 font resolver](https://github.com/flyingsaucerproject/flyingsaucer/blob/v10.8.0/flying-saucer-pdf/src/main/java/org/xhtmlrenderer/pdf/ITextFontResolver.java#L455-L482), which returns the first usable family match rather than checking coverage for each glyph.

R8 is the exact tested upstream legacy release, not a claim about all vendor forks, R8 prereleases, or products labelled 8.x. A different deployed artifact should be checked by its Maven group/artifact/version.

## Reproduce

Run from repository root on JDK 21 with Maven. Font setup also needs Bash, curl, and uv. macOS PDFKit is optional and reads the already-finished PDFs; it is not a rendering dependency of the converter.

```sh
./scripts/prepare-fonts.sh
./scripts/native-matrix.sh
# Optional, macOS only: check observed output and write PNG previews.
swift scripts/verify-native-matrix.swift \
  target/native-matrix/fs-10.8.0-unchanged.pdf target/native-matrix/fs-10.8.0-control.pdf \
  target/native-matrix/fs-r8-unchanged.pdf target/native-matrix/fs-r8-control.pdf
```

Both Maven profiles use Flying Saucer's own XML reader and renderer with their normal PDF backend. No transform, custom renderer, Chromium, ICU4J, or PDFBox is involved in this matrix. Mac mini ARM64, macOS 26.2, OpenJDK 21.0.12.1: four PDF renders succeeded and the read-only [verification](native-evidence/results.txt) passed its expected-negative and positive-control assertions.
