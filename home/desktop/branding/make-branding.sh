#!/usr/bin/env bash
# Draws the lock screen's bottom banner in the style of Win7's
# "<flag> Windows 7 Ultimate": "<snowflake> NixOS <release>", white Segoe UI
# with a soft shadow. Output: 350x50 PNG, the size the lock screen expects.
# usage: make-branding.sh <nix-snowflake.svg> <SegoeUI.ttf> <release> <out.png>
set -euo pipefail
logo=$1; font=$2; release=$3; out=$4
tmp=$(mktemp -d)
cd "$tmp"

S=4                       # draw at 4x, scale down at the end
W=$((350*S)); H=$((50*S))

# The logo's two blues, brightened so they stand out on the blue lock
# screen the way the colourful Windows flag does
sed -e "s/#415e9a/#4fa8ff/I; s/#4a6baf/#5fb2ff/I; s/#5277c3/#70bcff/I" \
    -e "s/#699ad7/#bfe4ff/I; s/#7eb1dd/#d3ecff/I; s/#7ebae4/#e4f4ff/I" "$logo" > logo.svg
magick -background none -density 1200 logo.svg -resize x$((30*S)) logo.png
# Each word gets its own layer so they can sit on a shared baseline
magick -background none -fill white -font "$font" -pointsize $((33*S)) label:"NixOS" name.png
magick -background none -fill white -font "$font" -pointsize $((21*S)) label:"$release" rel.png

lw=$(magick identify -format %w logo.png)
nw=$(magick identify -format %w name.png); nh=$(magick identify -format %h name.png)
rw=$(magick identify -format %w rel.png);  rh=$(magick identify -format %h rel.png)
gap1=$((7*S)); gap2=$((7*S))
total=$((lw + gap1 + nw + gap2 + rw))
x0=$(( (W - total) / 2 ))
base=$((37*S))                     # text baseline, like the original
# label: puts the baseline ~ at 79% of the box height for Segoe UI
ny=$(( base - nh*79/100 ))
ry=$(( base - rh*79/100 ))
ly=$(( base - $(magick identify -format %h logo.png) + 2*S ))

magick -size ${W}x${H} xc:none \
  logo.png -geometry +${x0}+${ly} -composite \
  name.png -geometry +$((x0 + lw + gap1))+${ny} -composite \
  \( rel.png -channel A -evaluate multiply 0.92 +channel \) \
    -geometry +$((x0 + lw + gap1 + nw + gap2))+${ry} -composite \
  fg.png

# Win7's banner has a soft dark-blue glow under the white text
magick fg.png -background 'rgb(0,30,70)' -shadow 60x$((2*S))+0+$((1*S)) shadow.png
magick -size ${W}x${H} xc:none \
  \( shadow.png -gravity center -crop ${W}x${H}+0+0 +repage \) -composite \
  fg.png -composite \
  -filter Lanczos -resize 350x50 -define png:color-type=6 "$out"

rm -rf "$tmp"
