{ ... }:

{
  programs.zsh = {
    enable = true;

    # the fish stuff
    autosuggestion = {
      enable = true;
      highlight = "fg=#8a8a8a";
    };
    setOptions = [ "INTERACTIVE_COMMENTS" ];
    syntaxHighlighting = {
      enable = true;  # valid commands green, typos red
      styles.comment = "fg=#8a8a8a"; 
    };
    enableCompletion = true;
    historySubstringSearch.enable = true;  # up-arrow filters by what you typed
    autocd = true;                     # type a dir name, cd into it

    history = {
      size = 50000;
      ignoreDups = true;
      ignoreSpace = true;              # commands starting with space skip history
      share = true;                    # all terminals share one history
    };

    initContent = ''
      # fish-like completion behavior: case-insensitive + arrow-key menu
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
      zstyle ':completion:*' menu select

      # lets zsh use the bash-style completion below (compgen/complete)
      autoload -Uz bashcompinit && bashcompinit

      nvim() {
        for f in "$@"; do
          if [ -e "$f" ] && [ ! -w "$f" ]; then
            sudo -E nvim "$@"
            return
          fi
        done
        command nvim "$@"
      }

      # After a successful rebuild: if features.nix differs from the last
      # commit (toggles waiting to be applied), commit + push it now that they
      # actually built. Message lists what changed, e.g. "caelestia off".
      _snow_commit_features() {
        local flake=$1
        git -C $flake diff --quiet HEAD -- features.nix 2>/dev/null && return 0
        local changes
        changes=$(git -C $flake diff -U0 HEAD -- features.nix \
          | sed -nE 's/^\+  ([A-Za-z0-9_-]+) = (true|false);.*/\1 \2/p' \
          | sed 's/ true$/ on/; s/ false$/ off/' | paste -sd, - | sed 's/,/, /g')
        git -C $flake add features.nix
        git -C $flake commit -m "snow toggle: ''${changes:-features.nix}" > /dev/null
        git -C $flake push
        echo "snow: features applied + committed (''${changes:-features.nix})"
      }

      snow() {
        local flake=/etc/nixos
        local pkgfile=$flake/home/packages.nix
        local featfile=$flake/features.nix

        # /etc/nixos belongs to audxius (tmpfiles rule in configuration.nix,
        # re-applied on every rebuild), so git and file edits run as you —
        # only nixos-rebuild needs sudo.

        case "$1" in
          --help|help)
            cat << 'HELPEOF'
snow - declarative nixos package manager (kinda)

  snow -Ss <query>                           search packages (like the website)
  snow -S <pkg> [<pkg> ...] [--comment "x"]  install package(s): edit packages.nix, rebuild, commit, push
                                             (with a batch, every package gets the comment)
  snow -Syu                                  update flake inputs, rebuild, commit, push
  snow -R <pkg> [<pkg> ...]                  remove package(s) + their comments, rebuild, commit, push
  snow features                              list optional features (features.nix) and their state
  snow toggle <feature> [on|off]             flip (or set) a feature — NOT applied until the next rebuild
                                             (snow rebuild / -S / -R / -Syu), which then commits + pushes it
  snow sync                                  add + commit + pull + push, fully sync with the repo
  snow test                                  TRY the current config now, WITHOUT a boot entry
                                             (if it's broken, just reboot — you're back on the last good one)
  snow rebuild                               rebuild the system from /etc/nixos (+ commit pending toggles)
  snow edit <file.nix>                       edit any config file (tab completion works)
  snow --help                                this
  snow <anything else>                       passed to git in /etc/nixos (status, log, push, ...)

features (features.nix, flip with: snow toggle <feature> [on|off], apply with: snow rebuild):
HELPEOF
            snow features
            ;;
          test)
            # Activates now but adds no generation / boot entry, so a broken
            # config can't eat your bootable generations. Reboot = undo.
            # (Pending toggles are NOT committed — do that with snow rebuild.)
            sudo nixos-rebuild test --flake $flake#wither
            ;;
          rebuild)
            sudo nixos-rebuild switch --flake $flake#wither || return 1
            _snow_commit_features $flake
            ;;
          -Ss)
            shift
            nh search "$@"
            ;;
          edit)
            shift
            if [ -z "$1" ]; then
              echo "usage: snow edit <file.nix>"
              return 1
            fi
            if [ -e "$flake/$1" ]; then
              nvim "$flake/$1"
            elif [ -e "$flake/home/$1" ]; then
              nvim "$flake/home/$1"
            else
              echo "snow: $1 not found in $flake or $flake/home"
              return 1
            fi
            ;;
          features)
            # compare against the last commit to mark toggles not applied yet
            local committed
            committed=$(mktemp)
            git -C $flake show HEAD:features.nix > "$committed" 2>/dev/null
            awk '
              FILENAME == ARGV[1] {
                if ($0 ~ /^  [A-Za-z0-9_-]+ = (true|false);/) old[$1] = $3
                next
              }
              /^  [A-Za-z0-9_-]+ = (true|false);/ {
                pend = ($1 in old && old[$1] != $3) ? "   (pending — snow rebuild)" : ""
                printf "  %-15s %s%s\n", $1, ($3 == "true;") ? "on" : "off", pend
              }
            ' "$committed" "$featfile"
            rm -f "$committed"
            ;;
          toggle)
            shift
            local feat="$1" want="$2"
            if [ -z "$feat" ]; then
              echo "usage: snow toggle <feature> [on|off]"
              snow features
              return 1
            fi
            case "$feat" in
              *[!A-Za-z0-9_-]*)
                echo "snow: bad feature name: $feat"
                return 1
                ;;
            esac

            local cur
            cur=$(sed -nE "s/^  $feat = (true|false);.*/\1/p" "$featfile")
            if [ -z "$cur" ]; then
              echo "snow: no feature '$feat' in features.nix, available:"
              snow features
              return 1
            fi

            local new
            case "$want" in
              on|true)   new=true ;;
              off|false) new=false ;;
              "")        if [ "$cur" = true ]; then new=false; else new=true; fi ;;
              *)
                echo "usage: snow toggle <feature> [on|off]"
                return 1
                ;;
            esac

            local state
            if [ "$new" = true ]; then state=on; else state=off; fi
            if [ "$new" = "$cur" ]; then
              echo "snow: $feat is already $state"
              return 0
            fi

            local tmp
            tmp=$(mktemp)
            sed -E "s/^(  $feat = )(true|false);/\1$new;/" "$featfile" > "$tmp" && cat "$tmp" > "$featfile"
            rm -f "$tmp"

            echo "snow: $feat -> $state (not applied yet — toggle more, then: snow rebuild)"
            ;;
          sync)
            git -C $flake add -A
            if ! git -C $flake diff --cached --quiet; then
              git -C $flake commit -m "snow sync: $(date +%F_%H:%M)" > /dev/null
            fi
            if ! git -C $flake pull --rebase; then
              echo "snow: conflicts with remote, opening meld..."
              git -C $flake mergetool
              if ! git -C $flake -c core.editor=true rebase --continue; then
                echo "snow: rebase unfinished — resolve whats left, then: snow rebase --continue (or snow rebase --abort to undo)"
                return 1
              fi
            fi
            git -C $flake push && echo "snow: in sync with remote"
            ;;
          -Syu)
            nix flake update --flake $flake
            echo "snow: flake updated, rebuilding..."
            if sudo nixos-rebuild switch --flake $flake#wither; then
              git -C $flake add flake.lock
              if ! git -C $flake diff --cached --quiet; then
                git -C $flake commit -m "snow update: $(date +%F)" > /dev/null
                git -C $flake push
              fi
              echo "snow: system up to date"
              _snow_commit_features $flake
            else
              git -C $flake checkout flake.lock
              echo "snow: rebuild failed, flake.lock reverted"
              return 1
            fi
            ;;
          -S)
            shift
            local comment=""
            local pkgs=()
            while [ $# -gt 0 ]; do
              case "$1" in
                --comment)
                  comment="$2"
                  shift 2
                  ;;
                *)
                  pkgs+=("$1")
                  shift
                  ;;
              esac
            done

            if [ "''${#pkgs[@]}" -eq 0 ]; then
              echo "usage: snow -S <package> [<package> ...] [--comment \"text\"]"
              return 1
            fi

            local toadd=()
            local pkg
            for pkg in "''${pkgs[@]}"; do
              if grep -Fxq "    $pkg" "$pkgfile"; then
                echo "snow: $pkg is already installed"
              else
                toadd+=("$pkg")
              fi
            done

            if [ "''${#toadd[@]}" -eq 0 ]; then
              return 0
            fi

            local bak
            bak=$(mktemp)
            cp "$pkgfile" "$bak"

            awk -v pkgs="''${toadd[*]}" -v com="$comment" '
              /^  \];/ && !done {
                n = split(pkgs, arr, " ")
                for (j = 1; j <= n; j++) {
                  if (com != "") print "    # " com
                  print "    " arr[j]
                }
                done = 1
              }
              { print }
            ' "$bak" > "$pkgfile"

            echo "snow: added ''${toadd[*]}, rebuilding..."
            if sudo nixos-rebuild switch --flake $flake#wither; then
              git -C $flake add home/packages.nix
              git -C $flake commit -m "snow install: ''${toadd[*]}" > /dev/null
              git -C $flake push
              echo "snow: installed ''${toadd[*]}"
              _snow_commit_features $flake
            else
              cp "$bak" "$pkgfile"
              echo "snow: rebuild failed, packages.nix restored (typo in a package name? try: snow -Ss <name>)"
              return 1
            fi
            ;;
          -R)
            shift
            if [ $# -eq 0 ]; then
              echo "usage: snow -R <package> [<package> ...]"
              return 1
            fi

            local todel=()
            local pkg
            for pkg in "$@"; do
              if grep -Fxq "    $pkg" "$pkgfile"; then
                todel+=("$pkg")
              else
                echo "snow: $pkg is not in packages.nix"
              fi
            done

            if [ "''${#todel[@]}" -eq 0 ]; then
              return 1
            fi

            local bak
            bak=$(mktemp)
            cp "$pkgfile" "$bak"

            awk -v pkgs="''${todel[*]}" '
              BEGIN {
                n = split(pkgs, arr, " ")
                for (j = 1; j <= n; j++) want["    " arr[j]] = 1
              }
              { lines[NR] = $0 }
              END {
                for (i = 1; i <= NR; i++) {
                  if (lines[i] in want) {
                    if (i > 1 && lines[i-1] ~ /^    #/) skip[i-1] = 1
                    skip[i] = 1
                  }
                }
                for (i = 1; i <= NR; i++) if (!(i in skip)) print lines[i]
              }
            ' "$bak" > "$pkgfile"

            echo "snow: removed ''${todel[*]}, rebuilding..."
            if sudo nixos-rebuild switch --flake $flake#wither; then
              git -C $flake add home/packages.nix
              git -C $flake commit -m "snow remove: ''${todel[*]}" > /dev/null
              git -C $flake push
              echo "snow: removed ''${todel[*]}"
              _snow_commit_features $flake
            else
              cp "$bak" "$pkgfile"
              echo "snow: rebuild failed, packages.nix restored"
              return 1
            fi
            ;;
          *)
            git -C $flake "$@"
            ;;
        esac
      }

      # tab completion for snow
      _snow_completions() {
        local cur="''${COMP_WORDS[COMP_CWORD]}"
        if [ "''${COMP_WORDS[1]}" = "edit" ]; then
          # top-level files, home/ files by bare name, and feature folders as dir/file.nix
          local files
          files=$( (cd /etc/nixos 2>/dev/null && ls *.nix 2>/dev/null; ls */*.nix 2>/dev/null | grep -v '^home/'); (cd /etc/nixos/home 2>/dev/null && ls *.nix 2>/dev/null) )
          COMPREPLY=( $(compgen -W "$files" -- "$cur") )
        elif [ "''${COMP_WORDS[1]}" = "toggle" ]; then
          if [ "$COMP_CWORD" -eq 2 ]; then
            local feats
            feats=$(sed -nE 's/^  ([A-Za-z0-9_-]+) = (true|false);.*/\1/p' /etc/nixos/features.nix 2>/dev/null)
            COMPREPLY=( $(compgen -W "$feats" -- "$cur") )
          elif [ "$COMP_CWORD" -eq 3 ]; then
            COMPREPLY=( $(compgen -W "on off" -- "$cur") )
          fi
        elif [ "$COMP_CWORD" -eq 1 ]; then
          COMPREPLY=( $(compgen -W "-S -R -Ss -Syu sync test rebuild edit toggle features --help status log push pull diff add commit" -- "$cur") )
        fi
      }
      complete -F _snow_completions snow
        '';
  };

  # clean prompt: no audxius@wither, just dir + git branch (+ ssh host when remote)
  programs.starship.enable = true;

  # Ctrl+R fuzzy history search, Ctrl+T fuzzy file finder
  programs.fzf.enable = true;
}
