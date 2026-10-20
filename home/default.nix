{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    # Apps (edited by `snow -S` / `snow -R`)
    ./packages.nix


    # Per-app configuration
    ./shell/bash.nix
    ./shell/fastfetch.nix
    ./desktop/gtk.nix
    ./shell/kitty.nix
    ./apps/nixcord.nix
    ./desktop/plasma.nix
    ./apps/zen-browser.nix
    ./shell/zsh.nix
    ./shell/zellij.nix
    ./apps/gimp.nix
    ./apps/godot.nix
    ./desktop/kded.nix
  ];

  home.username = "audxius";
  home.homeDirectory = "/home/audxius";
  home.stateVersion = "25.05";

  # For modrinth
  home.file = {
    ".jdks/jdk17".source = pkgs.jdk17;
    ".jdks/jdk21".source = pkgs.jdk21;
    ".jdks/jdk25".source = pkgs.jdk25;
  };
  # git identity + safe.directory come from the system-wide git config (modules/repo.nix)

  # Makes it so I dont need sudo to edit some files
  home.sessionVariables = {
    SUDO_EDITOR = "nvim";
    EDITOR = "nvim";
  };

  # Makes it so overrides the gtk backups so it doesnt break rebuilds
  home.file."${config.xdg.configHome}/gtk-2.0/gtkrc".force = lib.mkForce true;
}
