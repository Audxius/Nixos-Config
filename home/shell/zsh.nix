{ pkgs, inputs, ... }:

{
  imports = [ inputs.nix-index-database.homeModules.nix-index ];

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

      # tab completion for snow (the command itself is pkgs/snow)
      source ${pkgs.snow}/share/bash-completion/completions/snow
        '';
  };

  # one-line powerline prompt: [user] > [dir] > [git branch + changes] >
  # Tokyo Night (dark) colours; arrows need the Nerd Font.
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      # the git group only renders inside a repo; outside one, custom.nogit
      # closes the dir block instead so there's never a dangling sliver
      format = "$username[](fg:#3b4261 bg:#292e42)$directory\${custom.nogit}([](fg:#292e42 bg:#1f2335)$git_branch$git_status[](fg:#1f2335))$character";

      username = {
        show_always = true;
        style_user = "bg:#3b4261 fg:#c0caf5 bold";
        style_root = "bg:red fg:black bold";
        format = "[ $user ]($style)";
      };

      directory = {
        style = "bg:#292e42 fg:#7aa2f7";
        truncation_length = 100;   # full path (~ for home)
        truncate_to_repo = false;
        read_only = " ro";
        read_only_style = "bg:#292e42 fg:#7aa2f7";
        format = "[ $path$read_only ]($style)";
      };

      custom.nogit = {
        when = "! git rev-parse --is-inside-work-tree >/dev/null 2>&1";
        shell = [ "sh" ];
        format = "[](fg:#292e42)";
      };

      git_branch = {
        symbol = " ";
        style = "bg:#1f2335 fg:#9ece6a";
        format = "[ $symbol$branch ]($style)";
      };
      # spelled out in amber after the branch, e.g. "2 changed 1 new ↑1"
      git_status = {
        style = "bg:#1f2335 fg:#e0af68";
        conflicted = "\${count} conflict ";
        staged = "\${count} staged ";
        modified = "\${count} changed ";
        renamed = "\${count} renamed ";
        deleted = "\${count} deleted ";
        untracked = "\${count} new ";
        stashed = "\${count} stashed ";
        ahead = "↑\${count} ";
        behind = "↓\${count} ";
        diverged = "↑\${ahead_count} ↓\${behind_count} ";
        format = "([$all_status$ahead_behind]($style))";
      };

      # nothing when fine, red ✗ when the last command failed
      character = {
        success_symbol = " ";
        error_symbol = " [✗](bold red) ";
        vimcmd_symbol = " ";
      };
    };
  };

  # Ctrl+R fuzzy history search, Ctrl+T fuzzy file finder
  programs.fzf.enable = true;

  # `z fir` jumps to the most-used dir matching "fir", `zi` picks with fzf
  programs.zoxide.enable = true;

  # A project's .envrc (`use flake`) loads its dev shell on cd and unloads it
  # on leaving; nix-direnv caches it so it doesn't re-evaluate every time.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    silent = true;   # no "direnv: export +AR +AS ..." wall on every cd
  };

  # ls with icons + git status; also adds ll, la, lt (tree), lla
  programs.eza = {
    enable = true;
    icons = "auto";
    git = true;
  };

  # cat with syntax highlighting; "ansi" uses kitty's colours. -pp: no line
  # numbers/header, no pager. When piped it prints plain text like cat.
  programs.bat = {
    enable = true;
    config.theme = "ansi";
  };
  home.shellAliases.cat = "bat -pp";

  # Unknown command -> "cowsay is in: nix-shell -p cowsay"; `, cowsay` runs it
  # without installing. Database from the nix-index-database flake input.
  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;
}
