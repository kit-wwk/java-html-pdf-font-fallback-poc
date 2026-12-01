# Unchanged XHTML: page breaks, cross-page tables, pinned headers

**Result:** OpenHTMLtoPDF 1.2.1 is viable for this particular layout but not a page-for-page replacement. All four runs produced seven pages; the body rows landed on different pages. The control is a [synthetic XHTML fixture](../pagination-matrix/pagination.xhtml), not a copy of any production template. The same bytes went into each renderer (SHA-256 `1adb42531209cd518ee0e96f0bbdb43b6117ef963149594a5454e751e513374b`). No Chromium, HTML rewriting, or PDF post-processing. OpenHTMLtoPDF uses PDFBox internally as its renderer backend.

| Check | Flying Saucer upstream R8 and 10.8.0 | OpenHTMLtoPDF 1.2.1 with ICU |
| --- | --- | --- |
| Explicit `page-break-before: always` and `page-break-after: always` | PASS; section anchors on pp. 1, 2, 6, 7 | PASS; same anchors |
| Running page header via `position: running(...)` and `@page ... content: element(...)` | PASS; all 7 pages | PASS; all 7 pages |
| Footer page counters | PASS; all 7 pages | PASS; all 7 pages |
| 38 distinct table rows | PASS; table pages 2–5: 01–10 / 11–19 / 20–29 / 30–38 | PASS; table pages 2–5: 01–11 / 12–21 / 22–33 / 34–38 |
| Repeated table `thead`, with `-fs-table-paginate: paginate` and one adjacent row-group pair kept together | FAIL; missing on page 4, where the keep-together pair begins | PASS; header repeated on all four table pages; the pair fits on page 3 |
| Mixed Chinese, Arabic and Korean in one wrapped cell | FAIL; non-Latin glyphs absent | Visual glyphs present; text order not reliable when extracted with PDFKit |

The OpenHTMLtoPDF default run also repeated the table header on page 4 even though its kept-together pair started there. It is included as an additional layout control, not a recommendation for Arabic: the default renderer lacks the tested ICU bidi configuration, and the two OpenHTMLtoPDF modes have different row breaks. In the ICU variant the mixed cell visibly wraps to three lines; it is not a claim of full Arabic paragraph behavior. PDFKit returned row IDs out of text-extraction order around this mixed row on both OpenHTMLtoPDF outputs, even though they appear in order in the rendered pages. The verifier treats physical page placement, row presence, and raw extraction order as separate checks.

- PDFs: [R8](pagination-evidence/fs-r8.pdf) · [10.8.0](pagination-evidence/fs-10.8.0.pdf) · [OpenHTMLtoPDF default](pagination-evidence/01-openhtmltopdf-default.pdf) · [OpenHTMLtoPDF + ICU](pagination-evidence/02-openhtmltopdf-icu.pdf)
- PNGs: [Flying Saucer page 4](pagination-evidence/fs-10.8.0.page-4.png) · [OpenHTMLtoPDF + ICU page 4](pagination-evidence/02-openhtmltopdf-icu.page-4.png) · [wrapped mixed cell on page 3](pagination-evidence/02-openhtmltopdf-icu.page-3.png)
- [Read-only verification transcript](pagination-evidence/results.txt). The verification command passes when it reproduces both positive results and documented negative controls.
- Relevant upstream references: [page and table features](https://github.com/openhtmltopdf/openhtmltopdf/wiki/Page-features), [1.2.1 repeated-table-header fix](https://github.com/openhtmltopdf/openhtmltopdf/releases/tag/1.2.1).

## Reproduce

Run with Maven and JDK 21. The verifier is optional and uses macOS PDFKit after rendering. It does not alter the PDFs.

```sh
./scripts/prepare-fonts.sh
./scripts/pagination-matrix.sh
mkdir -p target/swift-module-cache
swift -module-cache-path target/swift-module-cache scripts/verify-pagination.swift target/pagination-matrix/*.pdf
```

## Migration decision

Keep existing templates unchanged for the next test. Render one anonymized real multipage table and one layout with the actual pinned header rule, against the application's exact Flying Saucer dependency and fonts, using small and large inputs. Compare repeated headers, clipping, row groups, page numbers, and page allocations. If page numbers are referenced externally or fixed pagination is required, a row moving pages is itself a regression. If the actual template uses CSS `position: sticky`, `position: fixed`, or different page-break rules, this fixture does not certify them. If copy/search/export matters, compare the workflow's actual reader or parser. Production parity, performance, and all other templates are **NOT RUN**.
