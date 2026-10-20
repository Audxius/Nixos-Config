{ inputs, pkgs, ... }:

{
  # Note: git, fastfetch, kitty and steam are NOT here — they're installed by
  # programs.git (modules/repo.nix), programs.fastfetch/kitty (home/shell/) and
  # programs.steam (modules/gaming.nix).
  home.packages = with pkgs; [
    # nh powers `snow -Ss` (package search)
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
