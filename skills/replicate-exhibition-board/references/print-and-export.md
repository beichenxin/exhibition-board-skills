# Print and export guide

## Set the output size

Use the printer's specifications for trim, bleed, color profile, and file format. Confirm the reading distance and target image resolution. Calculate each raster dimension as `round(length in mm / 25.4 × target ppi)`.

A portrait A3 sheet measures 297 × 420 mm. At 300 pixels per inch (ppi), the trimmed image is 3508 × 4961 px. With 3 mm bleed on every edge, the artwork covers 303 × 426 mm. Use the larger canvas only when the job requires that bleed.

For a PDF, retain vector text and linework where possible. Export one page per sheet at the requested physical size. Check page boxes, fonts, embedded images, and any required output profile. If the client requests a JPEG, rasterize the approved page at the target resolution and inspect small type after compression.

## Render an A3 PNG on macOS

The optional renderer uses Swift, AppKit, and WebKit. It requires macOS with an active desktop session and the Xcode Command Line Tools. It exports an opaque sRGB PNG with a white background, 3508 × 4961 px, and a density tag of 300 DPI. The output has no bleed.

1. Use trusted, static HTML. The page runs in WebKit with JavaScript enabled. Keep the HTML and its assets in a dedicated folder, with local asset paths relative to the HTML file.
2. Set the page to 1000 × 1414 CSS pixels with zero body margin. Keep essential content inside that rectangle. Remove animations and remote dependencies.
3. Run the following command from the `replicate-exhibition-board` skill directory. Choose a new output path to preserve a previous export.

```bash
bash scripts/render_a3.sh "boards/front.html" "boards/front.png"
```

Append further input and output pairs for batch rendering. The renderer waits for the document fonts and checks that HTML image elements decode. Inspect CSS backgrounds, font substitutions, clipping, and transparency separately. Each page has a 45-second timeout. If a page fails, earlier exports in the batch may already exist.

Use a color-managed print workflow when the printer specifies CMYK, an ICC output profile, bleed, or a PDF standard. The PNG renderer has a fixed canvas and color space.

## Prepare a layered Photoshop file

1. Match the source layout, assets, and approved composite to the same revision. Inventory layers from back to front. Group the background, headings, characters, product images, captions, and labels by the edits the recipient needs to make.
2. When isolating elements in HTML, use `visibility: hidden` to preserve layout geometry. Retain shadows, outlines, and pseudo-elements. Export transparent layers at the final scale and record each layer's offset and bounds.
3. Preserve masks, opacity, blend modes, color profile, and layer names. Use native Photoshop type layers for text that must stay editable. Identify any artwork or lettering supplied as pixels. Include font files only when redistribution is permitted.
4. Reopen the PSD and inspect its canvas, layer positions, visibility, text, and transparency. Compare a fresh composite of the layers with the approved export. A cached preview alone cannot establish that the layers match. State whether verification used Photoshop or a file parser.

For a source archive, extract a clean copy and verify its file list, checksums, linked assets, and final previews before delivery.
