package example.pdf;

import org.xhtmlrenderer.pdf.ITextRenderer;
import org.xhtmlrenderer.resource.XMLResource;

import java.io.InputStream;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;

/** Uses Flying Saucer’s own XHTML parser; never changes the resulting document. */
public final class NativeRender {
    private NativeRender() {
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 3) {
            throw new IllegalArgumentException("Usage: <XHTML path> <font directory> <output PDF>");
        }
        Path input = Path.of(args[0]).toAbsolutePath();
        Path fonts = Path.of(args[1]);
        Path output = Path.of(args[2]);
        ITextRenderer renderer = new ITextRenderer();
        for (String font : new String[]{"latin", "sc", "ar", "kr"}) {
            renderer.getFontResolver().addFont(fonts.resolve(font + ".ttf").toString(), "Identity-H", true);
        }
        try (InputStream source = Files.newInputStream(input)) {
            renderer.setDocument(XMLResource.load(source).getDocument(), input.toUri().toString());
        }
        renderer.layout();
        try (OutputStream stream = Files.newOutputStream(output)) {
            renderer.createPDF(stream);
        }
        System.out.println("Rendered with " + ITextRenderer.class.getProtectionDomain()
                .getCodeSource().getLocation().getPath() + " -> " + output);
    }
}
