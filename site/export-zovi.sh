#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
source_svg="$repo_root/public/brand/zovi.svg"
public_root=${1:-"$repo_root/public"}
output_root="$public_root/assets/zovi"

if ! command -v resvg >/dev/null 2>&1; then
  printf '%s\n' 'error: export-zovi.sh requires resvg (Linebender SVG renderer)' >&2
  exit 127
fi
expected_resvg_version=0.51.0
actual_resvg_version=$(resvg --version)
if [ "$actual_resvg_version" != "$expected_resvg_version" ]; then
  printf 'error: expected resvg %s, found %s\n' "$expected_resvg_version" "$actual_resvg_version" >&2
  exit 1
fi
if ! command -v python3 >/dev/null 2>&1; then
  printf '%s\n' 'error: export-zovi.sh requires Python 3 for favicon generation' >&2
  exit 127
fi
if [ ! -f "$source_svg" ]; then
  printf 'error: missing SVG master: %s\n' "$source_svg" >&2
  exit 1
fi

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/zovi-export.XXXXXX")
social_card_tmp="$repo_root/public/brand/zov-social-card-generated.png"
trap 'rm -rf "$tmp_dir"; rm -f "$social_card_tmp"' 0
trap 'exit 1' HUP INT TERM
sizes='16 24 32 48 64 128 256 512 1024'
optical_sizes='16 24 32'
optical_svg="$tmp_dir/zovi-optical.svg"
# Keep the approved path unchanged and derive a compact square viewBox with a margin.
drawing_bbox=$(resvg --query-bbox "$source_svg")
python3 - "$source_svg" "$optical_svg" "$drawing_bbox" <<'PYTHON'
import sys
import xml.etree.ElementTree as ET

source, destination, bounds = sys.argv[1:]
x, y, width, height = map(float, bounds.split(","))
side = max(width, height) * 1.07
left = x + (width - side) / 2
top = y + (height - side) / 2
tree = ET.parse(source, ET.XMLParser(target=ET.TreeBuilder(insert_comments=True)))
tree.getroot().set("viewBox", f"{left:.3f} {top:.3f} {side:.3f} {side:.3f}")
ET.indent(tree, space="  ")
tree.write(destination, encoding="utf-8", xml_declaration=True)
PYTHON
if cmp -s "$source_svg" "$optical_svg"; then
  printf '%s\n' 'error: failed to derive the compact optical viewBox from the SVG master' >&2
  exit 1
fi

render_set() {
  treatment=$1
  color=$2
  background=$3
  svg_source=$4
  suffix=$5
  style="$tmp_dir/$treatment.css"
  printf 'svg { color: %s !important; } path { fill: %s !important; }\n' "$color" "$color" > "$style"
  out_dir="$output_root/$treatment"
  mkdir -p "$out_dir"
  for size in $sizes; do
    output="$out_dir/zovi-$treatment-$size$suffix.png"
    if [ -n "$background" ]; then
      resvg --stylesheet "$style" --background "$background" --width "$size" --height "$size" "$svg_source" "$output"
    else
      resvg --stylesheet "$style" --width "$size" --height "$size" "$svg_source" "$output"
    fi
  done
}

render_set black-transparent '#000000' '' "$source_svg" ''
render_set white-transparent '#ffffff' '' "$source_svg" ''
render_set black-on-white '#000000' '#ffffff' "$source_svg" ''
render_set white-on-black '#ffffff' '#000000' "$source_svg" ''
resvg --width 1200 --height 630 "$repo_root/public/brand/zovi-social-card.svg" "$social_card_tmp"
mv "$social_card_tmp" "$output_root/zov-social-card.png"
for size in $optical_sizes; do
  for treatment in black-transparent white-transparent black-on-white white-on-black; do
    case "$treatment" in
      black-transparent) color='#000000'; background='' ;;
      white-transparent) color='#ffffff'; background='' ;;
      black-on-white) color='#000000'; background='#ffffff' ;;
      white-on-black) color='#ffffff'; background='#000000' ;;
    esac
    style="$tmp_dir/$treatment.css"
    printf 'svg { color: %s !important; } path { fill: %s !important; }\n' "$color" "$color" > "$style"
    output="$output_root/$treatment/zovi-$treatment-$size-optical.png"
    if [ -n "$background" ]; then
      resvg --stylesheet "$style" --background "$background" --width "$size" --height "$size" "$optical_svg" "$output"
    else
      resvg --stylesheet "$style" --width "$size" --height "$size" "$optical_svg" "$output"
    fi
  done
done
python3 - "$optical_svg" "$public_root" <<'PYTHON'
from pathlib import Path
import struct
import sys
import xml.etree.ElementTree as ET

source, public = map(Path, sys.argv[1:])
svg_namespace = "http://www.w3.org/2000/svg"
ET.register_namespace("", svg_namespace)
parser = ET.XMLParser(target=ET.TreeBuilder(insert_comments=True))
svg = ET.parse(source, parser=parser)
style = ET.SubElement(svg.getroot(), f"{{{svg_namespace}}}style")
style.text = "svg { color: #000; } @media (prefers-color-scheme: dark) { svg { color: #fff; } }"
ET.indent(svg, space="  ")
svg.write(public / "favicon.svg", encoding="utf-8", xml_declaration=True)

# ICO stores an image directory followed by the complete PNG payloads.
sizes = (16, 32)
directory = bytearray(struct.pack("<HHH", 0, 1, len(sizes)))
offset = len(directory) + 16 * len(sizes)
images = []
for size in sizes:
    png = (public / "assets/zovi/black-on-white" / f"zovi-black-on-white-{size}-optical.png").read_bytes()
    directory.extend(struct.pack("<BBBBHHII", size, size, 0, 0, 1, 32, len(png), offset))
    offset += len(png)
    images.append(png)
(public / "favicon.ico").write_bytes(directory + b"".join(images))
PYTHON
printf 'Exported Zovi PNGs and favicons to %s\n' "$public_root"
