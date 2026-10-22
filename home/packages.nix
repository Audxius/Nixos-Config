{ pkgs, ... }:

{
  # Note: git, fastfetch, kitty, steam and nh are NOT here — they're installed by
  # programs.git (configuration.nix), programs.fastfetch/kitty (home/shell/),
  # programs.steam and programs.nh (configuration.nix).
  home.packages = with pkgs; [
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
