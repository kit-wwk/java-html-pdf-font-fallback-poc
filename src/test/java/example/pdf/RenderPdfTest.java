package example.pdf;

import org.apache.pdfbox.Loader;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.rendering.PDFRenderer;
import org.apache.pdfbox.text.PDFTextStripper;
import org.apache.pdfbox.text.TextPosition;
import org.junit.jupiter.api.Test;

import javax.imageio.ImageIO;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.LinkedHashSet;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RenderPdfTest {
    @Test
    void rendersRealPdfAndProvesBaselineRegressionAndExplicitFontRuns() throws Exception {
        Path evidence = Path.of("target/evidence");
        RenderPdf.main(new String[]{evidence.toString()});
        try (PDDocument baseline = Loader.loadPDF(evidence.resolve("01-flying-saucer-baseline.pdf").toFile());
             PDDocument patched = Loader.loadPDF(evidence.resolve("02-flying-saucer-script-runs.pdf").toFile())) {
            Glyphs before = new Glyphs();
            Glyphs after = new Glyphs();
            assertEquals(1, baseline.getNumberOfPages());
            assertEquals(1, patched.getNumberOfPages());
            String missing = before.getText(baseline);
            String fixed = after.getText(patched);
            Files.writeString(evidence.resolve("baseline-extracted.txt"), missing, StandardCharsets.UTF_8);
            Files.writeString(evidence.resolve("script-runs-extracted.txt"), fixed, StandardCharsets.UTF_8);
            ImageIO.write(new PDFRenderer(baseline).renderImageWithDPI(0, 144), "PNG",
                    evidence.resolve("01-flying-saucer-baseline.png").toFile());
            ImageIO.write(new PDFRenderer(patched).renderImageWithDPI(0, 144), "PNG",
                    evidence.resolve("02-flying-saucer-script-runs.png").toFile());

            assertTrue(missing.contains("START") && missing.contains("FINISH"), missing);
            assertFalse(missing.contains("简体中文测试"), missing);
            assertFalse(missing.contains("한글 테스트"), missing);
            assertFalse(missing.contains("السلام عليكم"), missing);
            assertTrue(fixed.contains("简体中文测试") && fixed.contains("欢迎"), fixed);
            assertTrue(fixed.contains("한글 테스트") && fixed.contains("한국어"), fixed);
            assertTrue(fixed.contains("START") && fixed.contains("FINISH"), fixed);
            assertTrue(after.arabic.toString().contains("ﻢﻜﻴﻠﻋﻡﻼﺴﻟﺍ"),
                    "Expected joined presentation glyphs painted in visual RTL order: " + after.arabic);
            assertTrue(after.arabic.toString().contains("123"), after.arabic.toString());
            for (String font : Set.of("NotoSans-Regular", "NotoSansSC-Regular",
                    "NotoSansArabic-Regular", "NotoSansKR-Regular")) {
                assertTrue(after.fonts.stream().anyMatch(name -> name.endsWith("+" + font)),
                        "Expected embedded subset " + font + ": " + after.fonts);
            }
            assertTrue(fixed.contains("السلام عليكم") && fixed.contains("باللغة 123 العربية"), fixed);
            Files.writeString(evidence.resolve("embedded-fonts.txt"), String.join("\n", after.fonts) + "\n");
        }
    }

    static class Glyphs extends PDFTextStripper {
        final StringBuilder arabic = new StringBuilder();
        final Set<String> fonts = new LinkedHashSet<>();

        Glyphs() throws IOException {
            super();
        }

        @Override
        protected void processTextPosition(TextPosition position) {
            if (position.getFont().isEmbedded()) {
                String font = position.getFont().getName();
                fonts.add(font);
                if (font.contains("Arabic")) {
                    arabic.append(position.getUnicode().strip());
                }
            }
            super.processTextPosition(position);
        }
    }
}
