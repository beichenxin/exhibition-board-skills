# Exhibition Board Skills

Three [Agent Skills](https://agentskills.io/) for designing exhibition boards and checking them before print. Each skill covers a distinct decision about a board's layout, content, or image quality.

| If you need to… | Use this skill | What it checks |
| --- | --- | --- |
| Match one approved template | [Recreate a layout](skills/replicate-exhibition-board/SKILL.md) | Grid, image order, crop margins, typography, and editable layers |
| Fit different content or combine references | [Adapt a layout](skills/adapt-exhibition-board/SKILL.md) | Reading order, proportions, captions, and consistency across sheets |
| Find out why a print looks soft | [Check image clarity](skills/exhibition-board-clarity/SKILL.md) | Source pixels, placed size, effective resolution, and export settings |

The skills provide instructions for an agent. The design and inspection tools available in your environment determine which files the agent can edit or verify.

## Quick start

For Codex, download the [v1.0.0 source archive](https://github.com/beichenxin/exhibition-board-skills/archive/refs/tags/v1.0.0.zip) and extract it. Copy the complete folders you want from `skills/` into `~/.agents/skills/` for your account or `.agents/skills/` for one project. Keep each folder's name and contents together. Back up any existing folder with the same name before replacing it.

Start a new session and invoke a skill by name. Supply the project files, the intended sheet size, and the parts of the design that must stay fixed.

### Recreate a layout

> Use $replicate-exhibition-board to match the attached A3 template. Use my product photographs and keep all captions editable. Show me the product row before laying out the full sheet.

### Adapt a layout

> Use $adapt-exhibition-board to combine the grid from the first reference with the product grouping from the second. Fit the result to a landscape board and keep all six products visible.

### Check image clarity

> Use $exhibition-board-clarity to review the attached print PDF. The cover image occupies 200 mm of the sheet. Check it against a 200 ppi target and flag any labels that were rasterized.

For that last example, a crop 1200 pixels wide provides 152.4 ppi at 200 mm. The target requires at least 1575 visible pixels. This calculation helps you decide whether to replace the source image or investigate the export settings.

## Optional A3 renderer

The layout recreation skill includes a macOS utility that renders a local HTML board to a 3508 × 4961 px sRGB PNG at 300 ppi. It uses Swift and WebKit and requires an active macOS desktop session and the Xcode Command Line Tools. The other skills do not require this utility.

From the repository root, run the following command with a trusted, static HTML file designed for a 1000 × 1414 CSS pixel canvas.

```bash
bash skills/replicate-exhibition-board/scripts/render_a3.sh board.html board.png
```

The renderer executes page scripts. Use a dedicated directory for the page and its local assets. Choose a new output path if you need to retain an earlier export. For bleed, color management, and layered Photoshop delivery, see the [print and export guide](skills/replicate-exhibition-board/references/print-and-export.md).

## Verification

Run the offline rendering test on a Mac with the prerequisites above.

```bash
bash tests/render_a3.sh
```

The test creates a temporary HTML page and a local SVG. It checks dimensions, density, orientation, sampled colors, and error handling. For production work, inspect the final file at print size and confirm the printer's requirements.

See the [changelog](CHANGELOG.md) for release history.
