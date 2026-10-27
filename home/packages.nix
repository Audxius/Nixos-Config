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
    dotnet-sdk_10
    aseprite
    inkscape
    modrinth-app
    retroarch-full
    blender
    vscode
    wl-mirror
    blockbench
    godot
    winetricks
    wineWow64Packages.stable
  ];
}
