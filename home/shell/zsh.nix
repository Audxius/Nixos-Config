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

  # clean prompt: no audxius@wither, just dir + git branch (+ ssh host when remote)
  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;   # no blank line between prompts
      # dev shell (nix develop / direnv) as "❄ <name>"
      nix_shell = {
        symbol = "❄ ";
        format = "via [$symbol$name]($style) ";
      };
      # exit code of the last command when it failed
      status = {
        disabled = false;
        format = "[$symbol$status]($style) ";
        symbol = "✗ ";
      };
      cmd_duration.min_time = 3000;   # show run time for commands over 3s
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
