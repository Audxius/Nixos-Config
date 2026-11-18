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
    mullvad-browser # aliases only; stock, no extensions except Bitwarden (see zen-browser.nix)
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
    tor-browser
    mullvad
    mullvad-vpn
    mullvad-browser
    virtualbox
  ];
}
