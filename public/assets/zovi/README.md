<!--
SPDX-Prose-License-Identifier: CC-BY-4.0
SPDX-Code-Examples-License-Identifier: BSD-2-Clause
-->

# Zovi raster assets

The editable [SVG master](../../brand/zovi.svg) traces the approved artwork attached to Linear issue [ENT-119](https://linear.app/entropiee/issue/ENT-119/establish-zovi-mascot-and-monochrome-zov-visual-identity).

The SVG and its exports are covered by [Zov Brand Usage License 1.0](https://github.com/entropiee12/zov/blob/master/LICENSES/ZOV-Brand-Usage-1.0.txt); use them under its terms. The project claims Zov™ and Zovi™ as trademarks. The ™ symbol indicates a trademark claim and does not indicate registration.

The [social preview card](zov-social-card.png) is a 1200×630 PNG generated from the editable [card source](../../brand/zovi-social-card.svg), which embeds the canonical mascot path. Keep that path in sync with the SVG master if the mascot changes. The card source and PNG are covered by ZBUL-1.0. The documentation site uses them for Open Graph and X/Twitter link previews.

## Variants

- `black-transparent/`: black artwork on transparent pixels.
- `black-on-white/`: black artwork on a solid white background.
- `white-transparent/`: inverted white artwork on transparent pixels.
- `white-on-black/`: inverted white artwork on a solid black background.

Each treatment has square PNGs at 16, 24, 32, 48, 64, 128, 256, 512, and 1024 pixels. Transparent exports preserve the artwork's white negative spaces as transparent. The regular raster sizes share the master artwork and padding.

For 16, 24, and 32 px uses, `*-optical.png` files use the same approved path with a tighter, balanced viewBox. The exporter measures the source drawing and adds a margin around the full contour. This gives the mark more pixels while preserving its contour. Use the regular files when consistent padding across sizes matters. The SVG favicon and ICO use the compact viewBox.

## Regenerating the exports

From the repository root, run `sh site/export-zovi.sh` with `resvg` 0.51.0 and
Python 3.9 or later on your PATH. The script renders all PNGs and compact optical
sizes, the social preview card, then regenerates the theme-aware SVG favicon and
the 16/32 px ICO from the same source path. These tools are only needed to
regenerate artwork. The Pandoc site build publishes the checked-in files.
