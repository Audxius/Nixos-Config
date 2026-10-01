{ pkgs, ... }:

{
  # Note: git, fastfetch, and kitty are NOT here — they're already installed
  # by programs.git/fastfetch/kitty.enable in the other modules.
  home.packages = with pkgs; [
    #nh is needed for snow search to search the packages properly
    nh
    fd
    ripgrep
    neovim
    meld
    zed-editor
    zellij
    onlyoffice-desktopeditors
    telegram-desktop
    kdePackages.filelight
    kdePackages.kcalc
    vlc
    godot
    yt-dlp
    ffmpeg
    lutris
    brave-origin
    ente-auth
    trayscale
    signal-desktop
    obsidian
    krita
    dotnet-sdk_10
    aseprite
    steam
    samrewritten
    inkscape
    modrinth-app
    obs-studio
  ];
}
