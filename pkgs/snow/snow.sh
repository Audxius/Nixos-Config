# snow — a pacman-style front end for this NixOS config.
#
# Packages live in home/packages.nix, features in features.nix. snow edits
# them, rebuilds, and commits + pushes if the rebuild works (otherwise the
# file is put back). Anything it doesn't know is passed to git.

FLAKE=${SNOW_FLAKE:-/etc/nixos}
HOST=${SNOW_HOST:-$(hostname)}
PKGFILE=$FLAKE/home/packages.nix
FEATFILE=$FLAKE/features.nix
# Lenovo conservation mode: 1 = stop charging at ~80%
CONSERVATION=$(echo /sys/bus/platform/drivers/ideapad_acpi/*/conservation_mode)

git() { command git -C "$FLAKE" "$@"; }

rebuild() {
  sudo nixos-rebuild switch --flake "$FLAKE#$HOST" && commit_features
}

# Commit + push <file> with <message>
commit() {
  git add "$1"
  git diff --cached --quiet && return 0
  git commit -qm "$2" && git push
}

# Toggles in features.nix are committed once a rebuild has applied them
commit_features() {
  git diff --quiet HEAD -- features.nix && return 0
  local changes
  changes=$(git diff -U0 HEAD -- features.nix | sed -nE "s/^\+  ([A-Za-z0-9_-]+) = (true|false);.*/\1 \2/p" \
    | sed 's/ true$/ on/; s/ false$/ off/' | paste -sd, - | sed 's/,/, /g')
  commit features.nix "snow toggle: ${changes:-features.nix}"
  echo "snow: features applied (${changes:-features.nix})"
}

# Rebuild after editing <file>: commit with <message> on success, restore it on failure
apply() {
  local file=$1 msg=$2 backup=$3
  if rebuild; then
    commit "$file" "$msg"
    echo "snow: done ($msg)"
  else
    cp "$backup" "$FLAKE/$file"
    echo "snow: rebuild failed, $file restored"
    return 1
  fi
}

cmd_help() {
  cat << 'EOF'
snow - declarative nixos package manager (kinda)

  snow -Ss <query>                 search packages
  snow -S <pkg>...                 install: add to packages.nix, rebuild, commit, push
  snow -R <pkg>...                 remove
  snow -Syu                        update flake inputs, rebuild, commit, push
  snow rebuild                     rebuild (and commit pending toggles)
  snow features                    list features
  snow toggle <feature> [on|off]   flip a feature (applied on the next rebuild)
  snow edit <file>                 edit a config file by name or path
  snow battery [full|save]         charge to 100% / stop at ~80% (save again on boot)
  snow <anything else>             git in /etc/nixos

features:
EOF
  cmd_features
}

cmd_features() {
  # compare with the last commit to mark toggles not applied yet
  awk '
    FILENAME == ARGV[1] { if ($0 ~ /^  [A-Za-z0-9_-]+ = (true|false);/) old[$1] = $3; next }
    /^  [A-Za-z0-9_-]+ = (true|false);/ {
      pend = ($1 in old && old[$1] != $3) ? "   (pending — snow rebuild)" : ""
      printf "  %-15s %s%s\n", $1, ($3 == "true;") ? "on" : "off", pend
    }' <(git show HEAD:features.nix 2>/dev/null) "$FEATFILE"
}

cmd_toggle() {
  local feat=${1:-} want=${2:-} cur new
  [ -z "$feat" ] && { cmd_features; return 0; }
  case "$feat" in *[!A-Za-z0-9_-]*) echo "snow: bad feature name: $feat"; return 1 ;; esac

  cur=$(sed -nE "s/^  $feat = (true|false);.*/\1/p" "$FEATFILE")
  if [ -z "$cur" ]; then
    echo "snow: no feature '$feat', available:"
    cmd_features
    return 1
  fi
  case "$want" in
    on|true)   new=true ;;
    off|false) new=false ;;
    "")        if [ "$cur" = true ]; then new=false; else new=true; fi ;;
    *)         echo "usage: snow toggle <feature> [on|off]"; return 1 ;;
  esac

  local state=off
  [ "$new" = true ] && state=on
  if [ "$new" = "$cur" ]; then
    echo "snow: $feat is already $state"
  else
    sed -i -E "s/^(  $feat = )(true|false);/\1$new;/" "$FEATFILE"
    echo "snow: $feat -> $state (apply with: snow rebuild)"
  fi
}

cmd_edit() {
  [ -z "${1:-}" ] && { echo "usage: snow edit <file>"; return 1; }
  if [ -e "$FLAKE/$1" ]; then
    "${EDITOR:-nvim}" "$FLAKE/$1"
    return
  fi
  local matches
  matches=$(git ls-files --cached --others --exclude-standard | grep -E "(^|/)$(printf '%s' "$1" | sed 's/[.[\*^$]/\\&/g')$")
  case "$(printf '%s\n' "$matches" | grep -c .)" in
    0) echo "snow: $1 not found in $FLAKE"; return 1 ;;
    1) "${EDITOR:-nvim}" "$FLAKE/$matches" ;;
    *) echo "snow: more than one $1, pick one:"; printf '%s\n' "$matches" | sed 's/^/  /'; return 1 ;;
  esac
}

cmd_battery() {
  [ -e "$CONSERVATION" ] || { echo "snow: no Lenovo conservation mode on this machine"; return 1; }
  case "${1:-}" in
    "")       if [ "$(cat "$CONSERVATION")" = 1 ]; then
                echo "snow: battery save (stops at ~80%) — full charge: snow battery full"
              else
                echo "snow: battery full (charges to 100%) — back to ~80%: snow battery save"
              fi ;;
    full|off) echo 0 | sudo tee "$CONSERVATION" > /dev/null && cmd_battery ;;
    save|on)  echo 1 | sudo tee "$CONSERVATION" > /dev/null && cmd_battery ;;
    *)        echo "usage: snow battery [full|save]"; return 1 ;;
  esac
}

cmd_update() {
  local backup
  backup=$(mktemp)
  cp "$FLAKE/flake.lock" "$backup"
  nix flake update --flake "$FLAKE" && apply flake.lock "snow update: $(date +%F)" "$backup"
}

cmd_install() {
  [ $# -eq 0 ] && { echo "usage: snow -S <package>..."; return 1; }
  local add=() pkg
  for pkg in "$@"; do
    if grep -Fxq "    $pkg" "$PKGFILE"; then echo "snow: $pkg is already installed"; else add+=("$pkg"); fi
  done
  [ ${#add[@]} -eq 0 ] && return 0

  local backup
  backup=$(mktemp)
  cp "$PKGFILE" "$backup"
  # new lines go right before the closing `  ];`
  awk -v pkgs="${add[*]}" '/^  \];/ && !done { n = split(pkgs, a, " "); for (i = 1; i <= n; i++) print "    " a[i]; done = 1 } { print }' \
    "$backup" > "$PKGFILE"
  apply home/packages.nix "snow install: ${add[*]}" "$backup"
}

cmd_remove() {
  [ $# -eq 0 ] && { echo "usage: snow -R <package>..."; return 1; }
  local del=() pkg
  for pkg in "$@"; do
    if grep -Fxq "    $pkg" "$PKGFILE"; then del+=("$pkg"); else echo "snow: $pkg is not in packages.nix"; fi
  done
  [ ${#del[@]} -eq 0 ] && return 1

  local backup
  backup=$(mktemp)
  cp "$PKGFILE" "$backup"
  grep -vFx -f <(printf '    %s\n' "${del[@]}") "$backup" > "$PKGFILE"
  apply home/packages.nix "snow remove: ${del[*]}" "$backup"
}

cmd=${1:-help}
[ $# -gt 0 ] && shift
case "$cmd" in
  help|--help|-h) cmd_help ;;
  rebuild)        rebuild ;;
  -Ss)            nh search "$@" ;;
  -S)             cmd_install "$@" ;;
  -R)             cmd_remove "$@" ;;
  -Syu)           cmd_update ;;
  edit)           cmd_edit "$@" ;;
  features)       cmd_features ;;
  toggle)         cmd_toggle "$@" ;;
  battery)        cmd_battery "$@" ;;
  *)              git "$cmd" "$@" ;;
esac
