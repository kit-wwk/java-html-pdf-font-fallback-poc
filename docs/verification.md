# Verification record

Environment: Mac mini, macOS 26.2 on ARM64; OpenJDK 21.0.12.1; Flying Saucer PDF 10.2.0 (OpenPDF 3.0.3); ICU4J 77.1; PDFBox 3.0.7 for verification. No Chromium process is used by the POC.

| Case | Actual |
| --- | --- |
| Same original paragraph and registered fonts, baseline CSS fallback chain | Expected failure reproduced: Chinese, Arabic, and Korean missing; Latin and digits retained |
| Same source with per-run fonts in PDF output | PASS: Chinese, Arabic, Korean and surrounding Latin visible in both rows |
| Short Arabic joining and bidi | PASS: Arabic presentation glyphs appear in visual order for the first sentence; Arabic phrase with embedded 123 retains digit order. Both phrases extract in PDFBox |
| PDF embedded fonts | PASS: the actual content uses embedded Noto Sans, SC, Arabic and KR subsets |
| Layering, true mixed bidi across lines/pages, nested markup, arbitrary CSS and existing customer stack | NOT RUN; not part of this POC |

The baseline and proposed PDFs are regenerated from the same fixture. PDF screenshots were reviewed visually in addition to automated checks. Executed `mvn -B -ntp verify` (1 integration test passed) and the standalone Maven CLI (both PDFs written). See the extracted samples alongside the PDFs. In PDFBox's unsorted extraction, the script runs can follow the Latin fragments in content-stream order: visual success is not equivalent to semantic reading order.
