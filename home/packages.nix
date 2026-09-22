{ pkgs, ... }:

{
  # Note: git, fastfetch, and kitty are NOT here — they're already installed
  # by programs.git/fastfetch/kitty.enable in the other modules.
  home.packages = with pkgs; [
    #nh is needed for snow search to search the packages properly
    nh
    zed-editor
    zellij
    ripgrep
    neovim
    onlyoffice-desktopeditors
    telegram-desktop
    kdePackages.filelight
    meld
    vlc
    proton-vpn
    godot
    yt-dlp
    ffmpeg
    lutris
    fd
    brave-origin
    ente-auth
    trayscale
    signal-desktop
    obsidian
    krita
    kdePackages.kcalc
    distrobox
    distrobox-tui
    gimp
    steam-tui
    steam
    prismlauncher
    inkscape
    modrinth-app
  ];
}
