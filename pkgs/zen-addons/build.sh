#!/usr/bin/env bash
# Assemble each add-on (its own folder + the shared files it needs), lint it with
# Mozilla's web-ext (same checks as addons.mozilla.org) and write upload-ready zips to dist/.
#   ./build.sh            lint + build all of them
#   ./build.sh thread-only
set -euo pipefail
cd "$(dirname "$0")"

COMMON="settings.js schema-base.js ui.css ui.js options.html options.js popup.html popup.js"
FOCUS="blocked.html blocked.css blocked.js"
THEME="palettes.js effects.css theme-content.js JetBrainsMono.woff2 JetBrainsMono-Italic.woff2 JetBrainsMono-OFL.txt"
declare -A KIND=( [thread-only]=focus [subs-only]=focus [neon-reddit]=theme [neon-youtube]=theme [container-ips]=plain )

stage() { # stage <name> <dest>
  local name=$1 dest=$2 extra
  rm -rf "$dest"; mkdir -p "$dest"
  cp -r "$name"/. "$dest"/
  case ${KIND[$name]} in
    focus) extra="$COMMON $FOCUS" ;;
    theme) extra="$COMMON $THEME" ;;
    *)     extra="" ;; # self-contained
  esac
  for f in $extra; do cp "shared/$f" "$dest/"; done
  cp LICENSE "$dest/"
  rm -f "$dest"/icons/*.svg.bak
}

WEBEXT=(web-ext)
command -v web-ext >/dev/null || WEBEXT=(nix shell nixpkgs#web-ext -c web-ext)

mkdir -p dist
for name in "${@:-${!KIND[@]}}"; do
  dir="dist/src/$name"
  stage "$name" "$dir"
  ver=$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$name/manifest.json" | head -1)
  echo "== $name $ver"
  "${WEBEXT[@]}" lint --source-dir "$dir" --self-hosted=false --output text 2>&1 | sed 's/^/   /'
  "${WEBEXT[@]}" build --source-dir "$dir" --artifacts-dir dist --filename "$name-$ver.zip" --overwrite-dest >/dev/null
  echo "   -> dist/$name-$ver.zip"
done
