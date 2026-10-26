{ pkgs, ... }:

{
  imports = [
    ./packages.nix

    ./desktop/plasma.nix
    ./desktop/gtk.nix
    ./desktop/mime.nix

    ./shell/bash.nix
    ./shell/zsh.nix
    ./shell/kitty.nix
    ./shell/zellij.nix
    ./shell/fastfetch.nix
    ./shell/ssh.nix
    ./shell/ssh-work.nix

    ./apps/neovim.nix
    ./apps/zen-browser.nix
    ./apps/nixcord.nix
    ./apps/gimp.nix
    ./apps/syncthing.nix
    ./apps/buildlab.nix
  ];

  home.username = "audxius";
  home.homeDirectory = "/home/audxius";
  home.stateVersion = "25.05";

  home.sessionVariables = {
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";
  };

  # Java runtimes for Modrinth
  home.file = {
    ".jdks/jdk17".source = pkgs.jdk17;
    ".jdks/jdk21".source = pkgs.jdk21;
    ".jdks/jdk25".source = pkgs.jdk25;
  };
}
