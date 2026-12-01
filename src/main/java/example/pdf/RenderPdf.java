package example.pdf;

import com.ibm.icu.text.ArabicShaping;
import com.ibm.icu.text.Bidi;
import org.openpdf.text.pdf.BaseFont;
import org.xhtmlrenderer.pdf.ITextRenderer;

import java.io.InputStream;
import java.io.OutputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Trusted synthetic fixture only. This is not a general-purpose XHTML preprocessor. */
public final class RenderPdf {
    private static final Pattern ROW = Pattern.compile("(<p id=\"(?:mixed|numbers)\" class=\"mixed\">)([^<]+)(</p>)");
    private static final Pattern RUN = Pattern.compile(
            "(?<ar>\\p{IsArabic}[\\p{IsArabic}\\p{M}0-9 ]*)|(?<sc>\\p{IsHan}+)|(?<kr>\\p{IsHangul}+)");

    private RenderPdf() {
    }

    public static void main(String[] args) throws Exception {
        Path out = Path.of(args.length == 0 ? "target/evidence" : args[0]);
        Files.createDirectories(out);
        render(false, out.resolve("01-flying-saucer-baseline.pdf"));
        render(true, out.resolve("02-flying-saucer-script-runs.pdf"));
    }

    static void render(boolean scriptRuns, Path output) throws Exception {
        String html;
        try (InputStream fixture = RenderPdf.class.getResourceAsStream("/sample.xhtml")) {
            if (fixture == null) {
                throw new IllegalStateException("Missing test fixture");
            }
            html = new String(fixture.readAllBytes(), StandardCharsets.UTF_8);
        }
        if (scriptRuns) {
            Matcher rows = ROW.matcher(html);
            StringBuilder transformed = new StringBuilder();
            while (rows.find()) {
                String replacement = rows.group(1) + explicitRuns(rows.group(2)) + rows.group(3);
                rows.appendReplacement(transformed, Matcher.quoteReplacement(replacement));
            }
            html = rows.appendTail(transformed).toString();
        }
        ITextRenderer renderer = new ITextRenderer();
        for (String font : new String[]{"latin", "sc", "ar", "kr"}) {
            renderer.getFontResolver().addFont("target/fonts/" + font + ".ttf", BaseFont.IDENTITY_H, true);
        }
        renderer.setDocumentFromString(html);
        renderer.layout();
        try (OutputStream stream = Files.newOutputStream(output)) {
            renderer.createPDF(stream);
        }
    }

    static String explicitRuns(String text) throws Exception {
        Matcher runs = RUN.matcher(text);
        StringBuilder result = new StringBuilder();
        while (runs.find()) {
            String value = runs.group();
            String family;
            String suffix = "";
            if (runs.group("ar") != null) {
                family = "Noto Sans Arabic";
                String logical = value.stripTrailing();
                suffix = value.substring(logical.length());
                String shaped = new ArabicShaping(ArabicShaping.LETTERS_SHAPE).shape(logical);
                // Flying Saucer paints these inline runs left to right; adapt one short RTL run.
                // No claim is made about multi-line bidi, logical extraction or accessibility.
                value = new Bidi(shaped, Bidi.DIRECTION_RIGHT_TO_LEFT).writeReordered(Bidi.DO_MIRRORING);
            } else {
                family = runs.group("sc") != null ? "Noto Sans SC" : "Noto Sans KR";
            }
            runs.appendReplacement(result, Matcher.quoteReplacement(
                    "<span style=\"font-family: '" + family + "'\">" + value + "</span>" + suffix));
        }
        return runs.appendTail(result).toString();
    }
}
