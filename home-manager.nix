{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    # All the packages
    ./home/packages.nix

    #All the configs for the packages
    ./home/bash.nix
    ./home/fastfetch.nix
    ./home/gtk.nix
    ./home/kitty.nix
    ./home/nixcord.nix
    ./home/plasma.nix
    ./home/zen-browser.nix
    ./home/zsh.nix
    ./home/zellij.nix
    ./home/gimp.nix
    ./home/godot.nix
    ./home/kded.nix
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
  programs.git = {
    enable = true;
    settings = {
    user.name = "Audxius";
    user.email = "audxius@protonmail.com";
    safe.directory = "/etc/nixos";
    };
  };

  # Makes it so I dont need sudo to edit some files
  home.sessionVariables = {
    SUDO_EDITOR = "nvim";
    EDITOR = "nvim";
  };

  # Makes it so overrides the gtk backups so it doesnt break rebuilds
  home.file."${config.xdg.configHome}/gtk-2.0/gtkrc".force = lib.mkForce true;
}
