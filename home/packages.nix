{ pkgs, ... }:

{
  # Note: git, fastfetch, kitty and steam are NOT here — they're installed by
  # programs.git (configuration.nix), programs.fastfetch/kitty (home/shell/) and
  # programs.steam (configuration.nix).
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
    yt-dlp
    ffmpeg
    lutris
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
  ];
}
