# niri/auto-width.sh — per-app sizing that niri window rules can't express.
#
# writeShellApplication turns on errexit; a long-running watcher must survive
# a failed niri msg (e.g. the window already closed), so turn it back off.
#
# Watches niri's event stream. Only kitty and Dolphin ("tilers") get this:
#   tiler opens alone on its workspace  -> maximized to edges
#   tiler opens next to another window  -> it and the window that was focused
#                                          go 50/50, side by side
#   a tiler or one half of a split      -> what's left is re-tiled: a lone tiler
#   closes                                 is maximized, a lone other app gets
#                                          the size it had before the split,
#                                          2+ windows: focused + neighbour 50/50
# Godot's launcher passes --maximized; this catches its editor window, which
# the project manager starts without it (Godot ignores the niri window rule).
#
# niri rules can't ask "is this workspace empty?", so this keeps $RULES (included
# from config.kdl) in sync: while the focused workspace is empty it holds an
# open-maximized-to-edges rule for the tilers, otherwise it's empty and they
# open at the default half width right next to the focused window. That way
# neither case needs a visible resize after the window appears.
# Nothing else is touched.

set +o errexit

declare -A ws_of    # window id -> workspace id
declare -A app_of   # window id -> app id
declare -A pair_of  # window id -> the window it was split 50/50 with
declare -A before   # non-tiler partner id -> "max" or its width (px) pre-split
focused=""          # currently focused window id
prev_focused=""     # the one focused before it
RULES=$NIRI_TILING_RULES        # set by the service (niri/home.nix)
RULES_EMPTY=$NIRI_TILING_EMPTY  # rules for "focused workspace is empty"
mode=""             # "empty" or "busy": what RULES currently says
declare -A out_w     # workspace id -> logical width of its output
declare -A active_of # workspace id -> its active window id ("" if empty)
focused_ws=""        # focused workspace id

is_tiler() { # app-id
  [[ $1 == kitty || $1 == org.kde.dolphin ]]
}

win() { # id -> window JSON
  niri msg -j windows | jq -c --argjson id "$1" '.[] | select(.id == $id)'
}

# A maximized window is wider than a full-width column (which leaves gaps on
# both sides); niri's IPC has no maximized flag.
is_maximized() { # id
  local width out_w
  width=$(win "$1" | jq '.layout.window_size[0]')
  out_w=$(niri msg -j focused-output | jq '.logical.width')
  [[ -n $width ]] && (( width >= out_w - 32 ))
}

# Tiled columns on a workspace, one window id per column, minus $2.
columns() {
  niri msg -j windows | jq -r --argjson ws "$1" --argjson skip "${2:-0}" '
    [ .[] | select(.workspace_id == $ws and (.is_floating | not) and .id != $skip) ]
    | group_by(.layout.pos_in_scrolling_layout[0] // .id)
    | .[] | .[0].id'
}

is_tiled_on() { # id ws
  win "$1" | jq -e --argjson ws "$2" '.workspace_id == $ws and (.is_floating | not)' >/dev/null
}

maximize() { # id (maximize-window-to-edges is a toggle)
  if ! is_maximized "$1"; then
    niri msg action maximize-window-to-edges --id "$1"
  fi
}

write_rules() { # empty|busy
  if [[ $1 == "$mode" ]]; then return; fi
  mode=$1
  mkdir -p "$(dirname "$RULES")"
  if [[ $mode == empty ]]; then
    cp --no-preserve=mode "$RULES_EMPTY" "$RULES.tmp"
  else
    echo "// Written by niri-auto-width: focused workspace has windows." > "$RULES.tmp"
  fi
  mv "$RULES.tmp" "$RULES"
  niri msg action load-config-file
}

update_mode() { # from state kept up to date by workspace events, no IPC
  if [[ -n $focused_ws && -z ${active_of[$focused_ws]-} ]]; then
    write_rules empty
  else
    write_rules busy
  fi
}

refresh_out_w() {
  out_w=()
  local ws w
  while read -r ws w; do out_w[$ws]=$w; done < <(
    { niri msg -j outputs; niri msg -j workspaces; } | jq -rs '
      .[0] as $o | .[1][] | "\(.id) \($o[.output].logical.width // 1920)"')
}

on_open() { # id app ws floating
  local id=$1 app=$2 ws=$3 floating=$4 partner
  if [[ $floating == true || $ws == null ]]; then return; fi
  case $app in
    kitty | org.kde.dolphin)
      partner=$focused
      if [[ $partner == "$id" ]]; then partner=$prev_focused; fi
      if [[ -n $partner ]] && is_tiled_on "$partner" "$ws"; then
        if ! is_tiler "${app_of[$partner]-}"; then
          if is_maximized "$partner"; then
            before[$partner]=max
          else
            before[$partner]=$(win "$partner" | jq '.layout.window_size[0]')
          fi
        fi
        niri msg action set-window-width --id "$partner" "50%"
        niri msg action set-window-width --id "$id" "50%"
        pair_of[$id]=$partner pair_of[$partner]=$id
      else
        mapfile -t others < <(columns "$ws" "$id")
        if (( ${#others[@]} == 0 )); then maximize "$id"; fi
      fi
      ;;
    org.godotengine.*)
      maximize "$id"
      ;;
  esac
}

# After a tiler (or one half of a split) closes, re-tile what's left:
#   1 column   -> a tiler is maximized; any other app gets its pre-split size
#   2+ columns -> the focused window and its left neighbour (right if it's the
#                 first column) go 50/50, and the view is moved onto both
on_close() { # id ws app
  local id=$1 ws=$2 app=$3 left prev
  left=${pair_of[$id]-}
  unset "pair_of[$id]" "before[$id]"
  if [[ -n $left ]]; then
    prev=${before[$left]-}
    unset "pair_of[$left]" "before[$left]"
  fi
  if [[ -z $left ]] && ! is_tiler "$app"; then return; fi

  # One niri round trip for everything below (each one costs ~15 ms).
  local n cur nb curw nbw half resized=""
  read -r n cur nb curw nbw < <(niri msg -j windows | jq -r --argjson ws "$ws" '
    [ .[] | select(.workspace_id == $ws and (.is_floating | not)) ]
    | group_by(.layout.pos_in_scrolling_layout[0] // .id) as $c
    | ($c | map(any(.[]; .is_focused)) | index(true)) as $i
    | if ($c | length) == 0 then "0"
      elif ($c | length) == 1 then "1 \($c[0][0].id)"
      elif $i == null then "\($c | length)"
      else
        (if $i > 0 then $c[$i - 1] else $c[1] end)[0] as $n
        | ($c[$i][] | select(.is_focused)) as $f
        | [ ($c | length), $f.id, $n.id, $f.layout.window_size[0], $n.layout.window_size[0] ]
        | @tsv
      end')
  if [[ -z $n || $n == 0 ]]; then return; fi

  if (( n == 1 )); then
    local only=$cur
    if is_tiler "${app_of[$only]-}"; then
      maximize "$only"
    elif [[ $only == "$left" && $prev == max ]]; then
      maximize "$only"
    elif [[ $only == "$left" && -n $prev ]]; then
      niri msg action set-window-width --id "$only" "$prev"
    fi
    return
  fi
  if [[ -z $nb ]]; then return; fi  # nothing focused on that workspace

  # Usually both are already half width (e.g. closing several in a row); then
  # skip the resize and its wait and just move the view. 50% column width as
  # niri lays it out here (gaps + borders): 928 on a 1920 px output.
  half=$(( (${out_w[$ws]:-1920} - 64) / 2 ))
  if (( curw - half > 4 || half - curw > 4 )); then
    niri msg action set-window-width --id "$cur" "50%"
    resized=1
  fi
  if (( nbw - half > 4 || half - nbw > 4 )); then
    niri msg action set-window-width --id "$nb" "50%"
    resized=1
  fi
  pair_of[$cur]=$nb pair_of[$nb]=$cur
  if [[ -n $resized ]]; then
    sleep 0.35  # let the resize finish so the view lands on the final layout
  fi
  niri msg action focus-window --id "$nb"
  niri msg action focus-window --id "$cur"
}

niri msg -j event-stream | while read -r ev; do
  # Event name without spawning jq: most events (layout changes etc.) are noise.
  [[ $ev =~ ^\{\"([A-Za-z]+)\" ]] || continue
  case ${BASH_REMATCH[1]} in
    WorkspacesChanged)
      active_of=()
      while read -r ws aw foc; do
        active_of[$ws]=${aw/null/}
        if [[ $foc == true ]]; then focused_ws=$ws; fi
      done < <(jq -r '.WorkspacesChanged.workspaces[]
        | "\(.id) \(.active_window_id) \(.is_focused)"' <<<"$ev")
      refresh_out_w
      update_mode
      ;;
    WorkspaceActivated)
      if [[ $ev =~ \"id\":([0-9]+),\"focused\":true ]]; then
        focused_ws=${BASH_REMATCH[1]}
        update_mode
      fi
      ;;
    WorkspaceActiveWindowChanged)
      if [[ $ev =~ \"workspace_id\":([0-9]+),\"active_window_id\":([0-9]+|null) ]]; then
        active_of[${BASH_REMATCH[1]}]=${BASH_REMATCH[2]/null/}
        update_mode
      fi
      ;;
    WindowsChanged)
      # Initial snapshot: remember everything, don't touch it.
      ws_of=() app_of=()
      while read -r id ws app foc; do
        ws_of[$id]=$ws app_of[$id]=$app
        if [[ $foc == true ]]; then focused=$id; fi
      done < <(jq -r '.WindowsChanged.windows[]
        | "\(.id) \(.workspace_id) \(.app_id) \(.is_focused)"' <<<"$ev")
      update_mode
      ;;
    WindowFocusChanged)
      id=""
      if [[ $ev =~ \"id\":([0-9]+) ]]; then id=${BASH_REMATCH[1]}; fi
      if [[ -n $id && $id != "$focused" ]]; then
        prev_focused=$focused focused=$id
      fi
      ;;
    WindowOpenedOrChanged)
      read -r id ws app floating foc < <(jq -r '.WindowOpenedOrChanged.window
        | "\(.id) \(.workspace_id) \(.app_id) \(.is_floating) \(.is_focused)"' <<<"$ev")
      new=${ws_of[$id]+no} moved=""
      if [[ $new == no && ${ws_of[$id]} != "$ws" ]]; then moved=1; fi
      ws_of[$id]=$ws app_of[$id]=$app
      if [[ $foc == true && $id != "$focused" ]]; then
        prev_focused=$focused focused=$id
      fi
      if [[ $new != no ]]; then on_open "$id" "$app" "$ws" "$floating"; fi
      if [[ $new != no || -n $moved ]]; then update_mode; fi
      ;;
    WindowClosed)
      [[ $ev =~ \"id\":([0-9]+) ]] || continue
      id=${BASH_REMATCH[1]}
      ws=${ws_of[$id]-} app=${app_of[$id]-}
      unset "ws_of[$id]" "app_of[$id]"
      if [[ -n $ws && $ws != null ]]; then on_close "$id" "$ws" "$app"; fi
      update_mode
      ;;
  esac
done
