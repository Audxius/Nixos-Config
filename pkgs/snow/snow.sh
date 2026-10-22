# snow — a pacman-style front end for this NixOS config.
#
# Packages live in home/packages.nix and optional features in features.nix;
# snow edits those files, rebuilds, and commits + pushes on success (rolling the
# file back if the rebuild fails). Anything it doesn't know is passed to git.
#
# /etc/nixos belongs to audxius (configuration.nix), so edits and git run as you;
# only nixos-rebuild needs sudo.

FLAKE=${SNOW_FLAKE:-/etc/nixos}
HOST=${SNOW_HOST:-$(hostname)}
PKGFILE=$FLAKE/home/packages.nix
FEATFILE=$FLAKE/features.nix
# Lenovo conservation mode (ideapad_acpi): 1 = stop charging at ~80%
CONSERVATION=$(echo /sys/bus/platform/drivers/ideapad_acpi/*/conservation_mode)

rebuild() {
  sudo nixos-rebuild switch --flake "$FLAKE#$HOST"
}

# After a successful rebuild: if features.nix differs from the last commit
# (toggles waiting to be applied), commit + push it now that they actually
# built. The message lists what changed, e.g. "niri off".
commit_features() {
  git -C "$FLAKE" diff --quiet HEAD -- features.nix 2>/dev/null && return 0
  local changes
  changes=$(git -C "$FLAKE" diff -U0 HEAD -- features.nix \
    | sed -nE 's/^\+  ([A-Za-z0-9_-]+) = (true|false);.*/\1 \2/p' \
    | sed 's/ true$/ on/; s/ false$/ off/' | paste -sd, - | sed 's/,/, /g')
  git -C "$FLAKE" add features.nix
  git -C "$FLAKE" commit -m "snow toggle: ${changes:-features.nix}" > /dev/null
  git -C "$FLAKE" push
  echo "snow: features applied + committed (${changes:-features.nix})"
}

cmd_help() {
  cat << 'EOF'
snow - declarative nixos package manager (kinda)

  snow -Ss <query>                           search packages (like the website)
  snow -S <pkg> [<pkg> ...]                  install package(s): edit packages.nix, rebuild, commit, push
  snow -Syu                                  update flake inputs, rebuild, commit, push
  snow -R <pkg> [<pkg> ...]                  remove package(s), rebuild, commit, push
  snow features                              list optional features (features.nix) and their state
  snow toggle <feature> [on|off]             flip (or set) a feature — NOT applied until the next rebuild
                                             (snow rebuild / -S / -R / -Syu), which then commits + pushes it
  snow rebuild                               rebuild the system from /etc/nixos (+ commit pending toggles)
  snow edit <file>                           edit any config file, by name or path (tab completion works)
  snow battery [full|save]                   show / set charging: full = charge to 100%, save = stop at ~80%
                                             (back to save on every boot — configuration.nix)
  snow --help                                this
  snow <anything else>                       passed to git in /etc/nixos (status, log, push, ...)

features (features.nix, flip with: snow toggle <feature> [on|off], apply with: snow rebuild):
EOF
  cmd_features
}

cmd_features() {
  # compare against the last commit to mark toggles not applied yet
  local committed
  committed=$(mktemp)
  git -C "$FLAKE" show HEAD:features.nix > "$committed" 2>/dev/null
  awk '
    FILENAME == ARGV[1] {
      if ($0 ~ /^  [A-Za-z0-9_-]+ = (true|false);/) old[$1] = $3
      next
    }
    /^  [A-Za-z0-9_-]+ = (true|false);/ {
      pend = ($1 in old && old[$1] != $3) ? "   (pending — snow rebuild)" : ""
      printf "  %-15s %s%s\n", $1, ($3 == "true;") ? "on" : "off", pend
    }
  ' "$committed" "$FEATFILE"
  rm -f "$committed"
}

cmd_toggle() {
  local feat=${1:-} want=${2:-}
  if [ -z "$feat" ]; then
    cmd_features
    return 0
  fi
  case "$feat" in
    *[!A-Za-z0-9_-]*) echo "snow: bad feature name: $feat"; return 1 ;;
  esac

  local cur
  cur=$(sed -nE "s/^  $feat = (true|false);.*/\1/p" "$FEATFILE")
  if [ -z "$cur" ]; then
    echo "snow: no feature '$feat' in features.nix, available:"
    cmd_features
    return 1
  fi

  local new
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
    return 0
  fi

  local tmp
  tmp=$(mktemp)
  sed -E "s/^(  $feat = )(true|false);/\1$new;/" "$FEATFILE" > "$tmp" && cat "$tmp" > "$FEATFILE"
  rm -f "$tmp"
  echo "snow: $feat -> $state (not applied yet — toggle more, then: snow rebuild)"
}

cmd_edit() {
  if [ -z "${1:-}" ]; then
    echo "usage: snow edit <file>   (a name like zsh.nix, or a path like home/shell/zsh.nix)"
    return 1
  fi
  local target
  if [ -e "$FLAKE/$1" ]; then
    target=$FLAKE/$1
  else
    local matches
    matches=$(git -C "$FLAKE" ls-files --cached --others --exclude-standard | grep -E "(^|/)$(printf '%s' "$1" | sed 's/[.[\*^$]/\\&/g')$" || true)
    case "$(printf '%s\n' "$matches" | grep -c .)" in
      0) echo "snow: $1 not found in $FLAKE"; return 1 ;;
      1) target=$FLAKE/$matches ;;
      *) echo "snow: more than one $1, pick one:"; printf '%s\n' "$matches" | sed 's/^/  /'; return 1 ;;
    esac
  fi
  "${EDITOR:-nvim}" "$target"
}

cmd_battery() {
  if [ ! -e "$CONSERVATION" ]; then
    echo "snow: no Lenovo conservation mode on this machine"
    return 1
  fi
  local val
  case "${1:-}" in
    "")        if [ "$(cat "$CONSERVATION")" = 1 ]; then
                 echo "snow: battery save (stops at ~80%) — full charge: snow battery full"
               else
                 echo "snow: battery full (charges to 100%) — back to ~80%: snow battery save"
               fi
               return 0 ;;
    full|off)  val=0 ;;
    save|on)   val=1 ;;
    *)         echo "usage: snow battery [full|save]"; return 1 ;;
  esac
  echo "$val" | sudo tee "$CONSERVATION" > /dev/null || return 1
  cmd_battery
}

cmd_update() {
  nix flake update --flake "$FLAKE"
  echo "snow: flake updated, rebuilding..."
  if rebuild; then
    git -C "$FLAKE" add flake.lock
    if ! git -C "$FLAKE" diff --cached --quiet; then
      git -C "$FLAKE" commit -m "snow update: $(date +%F)" > /dev/null
      git -C "$FLAKE" push
    fi
    echo "snow: system up to date"
    commit_features
  else
    git -C "$FLAKE" checkout flake.lock
    echo "snow: rebuild failed, flake.lock reverted"
    return 1
  fi
}

cmd_install() {
  local pkgs=("$@") pkg
  if [ "${#pkgs[@]}" -eq 0 ]; then
    echo "usage: snow -S <package> [<package> ...]"
    return 1
  fi

  local toadd=()
  for pkg in "${pkgs[@]}"; do
    if grep -Fxq "    $pkg" "$PKGFILE"; then
      echo "snow: $pkg is already installed"
    else
      toadd+=("$pkg")
    fi
  done
  [ "${#toadd[@]}" -eq 0 ] && return 0

  local bak
  bak=$(mktemp)
  cp "$PKGFILE" "$bak"
  awk -v pkgs="${toadd[*]}" '
    /^  \];/ && !done {
      n = split(pkgs, arr, " ")
      for (j = 1; j <= n; j++) print "    " arr[j]
      done = 1
    }
    { print }
  ' "$bak" > "$PKGFILE"

  echo "snow: added ${toadd[*]}, rebuilding..."
  if rebuild; then
    git -C "$FLAKE" add home/packages.nix
    git -C "$FLAKE" commit -m "snow install: ${toadd[*]}" > /dev/null
    git -C "$FLAKE" push
    echo "snow: installed ${toadd[*]}"
    commit_features
  else
    cp "$bak" "$PKGFILE"
    echo "snow: rebuild failed, packages.nix restored (typo in a package name? try: snow -Ss <name>)"
    return 1
  fi
}

cmd_remove() {
  if [ $# -eq 0 ]; then
    echo "usage: snow -R <package> [<package> ...]"
    return 1
  fi
  local todel=() pkg
  for pkg in "$@"; do
    if grep -Fxq "    $pkg" "$PKGFILE"; then
      todel+=("$pkg")
    else
      echo "snow: $pkg is not in packages.nix"
    fi
  done
  [ "${#todel[@]}" -eq 0 ] && return 1

  local bak
  bak=$(mktemp)
  cp "$PKGFILE" "$bak"
  grep -vFx -f <(printf '    %s\n' "${todel[@]}") "$bak" > "$PKGFILE"

  echo "snow: removed ${todel[*]}, rebuilding..."
  if rebuild; then
    git -C "$FLAKE" add home/packages.nix
    git -C "$FLAKE" commit -m "snow remove: ${todel[*]}" > /dev/null
    git -C "$FLAKE" push
    echo "snow: removed ${todel[*]}"
    commit_features
  else
    cp "$bak" "$PKGFILE"
    echo "snow: rebuild failed, packages.nix restored"
    return 1
  fi
}

cmd=${1:-help}
[ $# -gt 0 ] && shift
case "$cmd" in
  help|--help|-h) cmd_help ;;
  rebuild)        rebuild && commit_features ;;
  -Ss)            nh search "$@" ;;
  -S)             cmd_install "$@" ;;
  -R)             cmd_remove "$@" ;;
  -Syu)           cmd_update ;;
  edit)           cmd_edit "$@" ;;
  features)       cmd_features ;;
  toggle)         cmd_toggle "$@" ;;
  battery)        cmd_battery "$@" ;;
  *)              git -C "$FLAKE" "$cmd" "$@" ;;
esac
