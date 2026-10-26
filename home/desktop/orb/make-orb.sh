#!/usr/bin/env bash
# Draws a Win7-style glass start orb with the NixOS snowflake.
# Output: orb.png, a 54x162 sprite (normal / hover / pressed, 54x54 each),
# the format AeroThemePlasma's SevenStart expects for customButtonImage.
# usage: make-orb.sh <nix-snowflake-white.svg> <outdir>
#   (nix-snowflake-white.svg is in nixpkgs#nixos-icons; needs imagemagick + librsvg)
# The result is committed as ./nix-orb.png, so this only reruns to redesign it.
set -euo pipefail
flake=$1; out=$2
cd "$out"

S=10              # draw at 10x, scale down at the end
F=$((54*S))       # frame size
R=$((18*S))       # sphere radius (36px sphere at +9,+9, like the stock orb)
C=$((27*S))       # centre
D=$((2*R))

# Sphere body: dark navy rim, deep blue middle, cyan glow from the bottom
magick -size $((D*2))x$((D*2)) radial-gradient:'#52e4ff'-'#0b4f8f' \
  -gravity center -crop ${D}x${D}+0+$((R*7/10)) +repage body_a.png
magick -size ${D}x${D} radial-gradient:'none'-'rgba(0,18,48,0.85)' body_rim.png
magick body_a.png body_rim.png -composite body.png

# Circle mask
magick -size ${D}x${D} xc:black -fill white -draw "circle $R,$R $R,2" mask.png

# Snowflake, white with a soft dark shadow so it reads on the blue
fs=$((R*125/100))
magick -background none -density 600 "$flake" -resize ${fs}x${fs} flake.png
magick flake.png -alpha extract -blur 0x$((S*8/10)) -background 'rgb(0,25,60)' -alpha shape \
  -channel A -evaluate multiply 0.8 +channel shadow.png
magick body.png \
  \( shadow.png -geometry +$(( (D-fs)/2 ))+$(( (D-fs)/2 + S )) \) -composite \
  \( flake.png  -geometry +$(( (D-fs)/2 ))+$(( (D-fs)/2 )) \) -composite body_flake.png

# Top gloss: a white ellipse fading downwards
magick -size ${D}x${D} gradient:'rgba(255,255,255,0.80)'-'rgba(255,255,255,0.04)' grad.png
magick -size ${D}x${D} xc:black -fill white \
  -draw "ellipse $R,$((R*58/100)) $((R*84/100)),$((R*56/100)) 0,360" -blur 0x$((S/2)) gloss_mask.png
magick grad.png \( gloss_mask.png -crop ${D}x$((R*115/100))+0+0 -background black -extent ${D}x${D} -alpha copy \) \
  -compose DstIn -composite gloss.png
magick body_flake.png gloss.png -composite sphere_raw.png

# Clip to the circle, then rim: dark outer edge + faint inner highlight
magick sphere_raw.png mask.png -alpha off -compose copy_opacity -composite \
  -fill none -stroke 'rgba(4,28,58,0.95)' -strokewidth $((S*6/10)) -draw "circle $R,$R $R,$((S*3/10))" \
  -stroke 'rgba(255,255,255,0.35)' -strokewidth $((S*4/10)) -draw "circle $R,$R $R,$((S*12/10))" \
  sphere.png

frame() { # $1 = brightness %, $2 = glow opacity (0 = none), $3 = out
  magick -size ${F}x${F} xc:"rgba(0,0,0,0)" -type TrueColorAlpha frame_bg.png
  if [ "$2" != "0" ]; then
    magick -size ${F}x${F} xc:none -fill "rgba(90,220,255,$2)" \
      -draw "circle $C,$C $C,$((C-R-S*3))" -blur 0x$((S*3)) frame_bg.png
  fi
  magick frame_bg.png -colorspace sRGB -type TrueColorAlpha \( sphere.png -modulate "$1,108" \) -geometry +$((C-R))+$((C-R)) -composite \
    -filter Lanczos -resize 54x54 -define png:color-type=6 "$3"
}
frame 100 0    f0.png   # normal
frame 116 0.9  f1.png   # hover: brighter, cyan halo
frame 92  0.6  f2.png   # pressed: a bit darker
magick f0.png f1.png f2.png -append +repage -define png:color-type=6 orb.png
