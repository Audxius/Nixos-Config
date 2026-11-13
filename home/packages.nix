{ pkgs, ... }:

{
  home.packages = with pkgs; [
    fd
    ripgrep
    meld
    zed-editor
    zellij
    onlyoffice-desktopeditors
    telegram-desktop
    kdePackages.filelight
    kdePackages.kcalc
    vlc
    yt-dlp
    ffmpeg
    brave-origin
    ente-auth
    trayscale
    obsidian
    krita
    aseprite
    inkscape
    modrinth-app
    retroarch-full
    blender
    vscode
    wl-mirror
    blockbench
    godot
    bottles
    gparted
    nextcloud-client
    zip
    codex
    localsend
  ];
}
