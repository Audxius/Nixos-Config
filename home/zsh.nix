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
    syntaxHighlighting.enable = true;  # valid commands green, typos red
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
            sudoedit "$@"
            return
          fi
        done
        command nvim "$@"
      }

      snow() {
        local flake=/etc/nixos
        local pkgfile=$flake/home/packages.nix
        # root runs git, but the github key is audxius's, so point ssh at it
        local gitssh="ssh -i /home/audxius/.ssh/id_ed25519 -o StrictHostKeyChecking=accept-new"

        case "$1" in
          --help|help)
            cat << 'HELPEOF'
snow - declarative nixos package manager (kinda)

  snow -Ss <query>                           search packages (like the website)
  snow -S <pkg> [<pkg> ...] [--comment "x"]  install package(s): edit packages.nix, rebuild, commit, push
                                             (with a batch, every package gets the comment)
  snow -Syu                                  update flake inputs, rebuild, commit, push
  snow -R <pkg> [<pkg> ...]                  remove package(s) + their comments, rebuild, commit, push
  snow sync                                  add + commit + pull + push, fully sync with the repo
  snow rebuild                               rebuild the system from /etc/nixos
  snow edit <file.nix>                       edit any config file (tab completion works)
  snow --help                                this
  snow <anything else>                       passed to git in /etc/nixos (status, log, push, ...)
HELPEOF
            ;;
          rebuild)
            sudo nixos-rebuild switch --flake $flake#wither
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
              sudoedit "$flake/$1"
            elif [ -e "$flake/home/$1" ]; then
              sudoedit "$flake/home/$1"
            else
              echo "snow: $1 not found in $flake or $flake/home"
              return 1
            fi
            ;;
          sync)
            sudo git -C $flake add -A
            if ! sudo git -C $flake diff --cached --quiet; then
              sudo git -C $flake commit -m "snow sync: $(date +%F_%H:%M)" > /dev/null
            fi
            if ! sudo GIT_SSH_COMMAND="$gitssh" git -C $flake pull --rebase; then
              echo "snow: conflicts with remote, opening meld..."
              sudo env WAYLAND_DISPLAY="$WAYLAND_DISPLAY" XDG_RUNTIME_DIR="$XDG_RUNTIME_DIR" DISPLAY="$DISPLAY" \
                git -C $flake mergetool
              if ! sudo git -C $flake -c core.editor=true rebase --continue; then
                echo "snow: rebase unfinished — resolve whats left, then: snow rebase --continue (or snow rebase --abort to undo)"
                return 1
              fi
            fi
            sudo GIT_SSH_COMMAND="$gitssh" git -C $flake push && echo "snow: in sync with remote"
            ;;
          -Syu)
            sudo nix flake update --flake $flake
            echo "snow: flake updated, rebuilding..."
            if sudo nixos-rebuild switch --flake $flake#wither; then
              sudo git -C $flake add flake.lock
              if ! sudo git -C $flake diff --cached --quiet; then
                sudo git -C $flake commit -m "snow update: $(date +%F)" > /dev/null
                sudo GIT_SSH_COMMAND="$gitssh" git -C $flake push
              fi
              echo "snow: system up to date"
            else
              sudo git -C $flake checkout flake.lock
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
            ' "$bak" | sudo tee "$pkgfile" > /dev/null

            echo "snow: added ''${toadd[*]}, rebuilding..."
            if sudo nixos-rebuild switch --flake $flake#wither; then
              sudo git -C $flake add home/packages.nix
              sudo git -C $flake commit -m "snow install: ''${toadd[*]}" > /dev/null
              sudo GIT_SSH_COMMAND="$gitssh" git -C $flake push
              echo "snow: installed ''${toadd[*]}"
            else
              sudo cp "$bak" "$pkgfile"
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
            ' "$bak" | sudo tee "$pkgfile" > /dev/null

            echo "snow: removed ''${todel[*]}, rebuilding..."
            if sudo nixos-rebuild switch --flake $flake#wither; then
              sudo git -C $flake add home/packages.nix
              sudo git -C $flake commit -m "snow remove: ''${todel[*]}" > /dev/null
              sudo GIT_SSH_COMMAND="$gitssh" git -C $flake push
              echo "snow: removed ''${todel[*]}"
            else
              sudo cp "$bak" "$pkgfile"
              echo "snow: rebuild failed, packages.nix restored"
              return 1
            fi
            ;;
          *)
            sudo GIT_SSH_COMMAND="$gitssh" git -C $flake "$@"
            ;;
        esac
      }

      # tab completion for snow
      _snow_completions() {
        local cur="''${COMP_WORDS[COMP_CWORD]}"
        if [ "''${COMP_WORDS[1]}" = "edit" ]; then
          local files
          files=$( (cd /etc/nixos 2>/dev/null && ls *.nix 2>/dev/null); (cd /etc/nixos/home 2>/dev/null && ls *.nix 2>/dev/null) )
          COMPREPLY=( $(compgen -W "$files" -- "$cur") )
        elif [ "$COMP_CWORD" -eq 1 ]; then
          COMPREPLY=( $(compgen -W "-S -R -Ss -Syu sync rebuild edit --help status log push pull diff add commit" -- "$cur") )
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
