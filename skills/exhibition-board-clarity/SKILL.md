---
name: exhibition-board-clarity
description: Diagnose and improve soft images, unreadable labels, and lost detail in exhibition boards, large posters, and print PDFs. Use when the layout is approved and the task concerns image quality, effective print resolution, or export settings.
---

# Check exhibition board clarity

Work from the approved layout and the actual delivery file. Record the intended print size, viewing distance, and output format. If a specification is missing, state the assumption behind any recommendation. Preserve the composition, copy, and order of the artwork unless the brief also requests a layout change.

## Measure the detail available at print size

For each important image, record the original pixel dimensions, the pixels remaining after cropping, and the physical size of the visible region on the sheet. Pair each pixel measurement with the same visible region in print.

Calculate both axes separately. Use the lower value to flag a potential resolution problem.

- **Effective pixels per inch (ppi)** = visible source pixels × 25.4 / placed length in mm
- **Minimum source pixels** = ceil(placed length in mm × target ppi / 25.4)

For example, a crop with 1200 visible pixels across 200 mm provides 152.4 ppi. A 200 ppi target requires at least 1575 pixels across that crop. Changing a file's density tag leaves the available detail unchanged.

For a PDF, use these optional Poppler commands to inspect the exported file.

```bash
pdfinfo -box "board.pdf"
pdfimages -list "board.pdf"
pdffonts "board.pdf"
```

Compare the reported image resolution with the source files. Upsampling or flattening can produce a high pixel count from a soft original. Inspect fine lines, faces, product details, and small labels at the same scale before and after export. Check whether text remains live, has been converted to outlines, or has been rasterized.

## Correct the cause

| Finding | Action |
| --- | --- |
| The original is sharp but the export is soft | Check downsampling, JPEG compression, transparency flattening, and the final raster dimensions. Export again from the editable layout. |
| A crop lacks enough source pixels | Retrieve the original, render the source model at higher resolution, or use a better view that fits the approved crop. |
| Labels and thin rules break up | Restore editable type and vector paths from the source. Verify spelling, line weights, and font embedding. |
| Fine details are already blurred in the source | Request better artwork or identify the remaining limitation. Treat any authorized reconstruction as a new illustration. |

When creating replacements, render prominent subjects separately. Match expression, pose, proportions, accessories, colors, and viewpoint. Check silhouettes, cutout edges, and small attachments. Use verified sources for logos, packaging text, and technical features. Compare the old and new crops at identical size and retain the replacement only if it improves legibility without changing the approved content.

## Verify and report

Reopen the final file. Review the full sheet for omissions and misplaced captions, then compare representative crops at 100% zoom. Confirm PDF page size or PNG dimensions and density metadata. If a physical proof is needed, print a selection of critical details at actual size with scaling disabled and inspect it at the intended viewing distance.

Report the affected region, measured resolution, correction, and remaining limitation. Distinguish on-screen inspection from a physical print proof.
