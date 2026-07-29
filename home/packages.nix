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
    brave
    onlyoffice-desktopeditors
    telegram-desktop
    kdePackages.filelight
    meld
    vlc
    # oxygen plasma style
    kdePackages.oxygen
    proton-vpn
    niri
    unityhub
    godot
    yt-dlp
    # Needed for yt-dlp
    ffmpeg
    # needed for work
    unixtools.netstat
    # Also for work
    iperf3
    # Irgi darbo reikalai
    ethtool
  ];
}
