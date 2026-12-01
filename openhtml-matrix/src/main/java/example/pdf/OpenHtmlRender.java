package example.pdf;

import com.openhtmltopdf.bidi.support.ICUBidiReorderer;
import com.openhtmltopdf.bidi.support.ICUBidiSplitter;
import com.openhtmltopdf.outputdevice.helper.BaseRendererBuilder.TextDirection;
import com.openhtmltopdf.pdfboxout.PdfRendererBuilder;

import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;

/** Unchanged local synthetic XHTML; no string manipulation or PDF post-processing. */
public final class OpenHtmlRender {
    private OpenHtmlRender() {
    }

    public static void main(String[] args) throws Exception {
        Path fixture = Path.of(args[0]);
        Path fonts = Path.of(args[1]);
        Path out = Path.of(args[2]);
        Files.createDirectories(out);
        render(fixture, fonts, out.resolve("01-openhtmltopdf-default.pdf"), false);
        render(fixture, fonts, out.resolve("02-openhtmltopdf-icu.pdf"), true);
    }

    private static void render(Path input, Path fonts, Path output, boolean rtl) throws Exception {
        PdfRendererBuilder builder = new PdfRendererBuilder();
        builder.withFile(input.toFile());
        builder.useFont(fonts.resolve("latin.ttf").toFile(), "Noto Sans");
        builder.useFont(fonts.resolve("sc.ttf").toFile(), "Noto Sans SC");
        builder.useFont(fonts.resolve("ar.ttf").toFile(), "Noto Sans Arabic");
        builder.useFont(fonts.resolve("kr.ttf").toFile(), "Noto Sans KR");
        if (rtl) {
            builder.useUnicodeBidiSplitter(new ICUBidiSplitter.ICUBidiSplitterFactory());
            builder.useUnicodeBidiReorderer(new ICUBidiReorderer());
            builder.defaultTextDirection(TextDirection.LTR);
        }
        try (OutputStream stream = Files.newOutputStream(output)) {
            builder.toStream(stream);
            builder.run();
        }
    }
}
