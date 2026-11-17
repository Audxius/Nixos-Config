{ pkgs, ... }:

let
  # Brave = the "real me" browser: bank, Revolut, shops and anything else in my own name.
  # Zen (behind Mullvad, per-container exit IPs) is for aliases only. Brave always runs
  # outside the VPN (mullvad-exclude), so the real IP only ever sits next to the real name
  # and the two never share an IP. Every launch goes through this wrapper (menu + terminal);
  # Brave is single-instance, so a second, tunnelled copy can't sneak in.
  # Needs the ct-mark fix in system/mullvad-tailscale.nix, else it gets no internet.
  brave-real-me =
    let
      brave = pkgs.brave-origin;
      launcher = pkgs.writeShellScript "brave-origin" ''
        exec /run/wrappers/bin/mullvad-exclude ${brave}/bin/brave-origin "$@"
      '';
    in
    pkgs.symlinkJoin {
      name = "brave-origin-real-me";
      paths = [ brave ];
      postBuild = ''
        rm $out/bin/brave-origin
        ln -s ${launcher} $out/bin/brave-origin
        for f in $out/share/applications/*.desktop; do
          src=$(readlink -f "$f"); rm "$f"
          sed -e "s|${brave}/bin/brave-origin|$out/bin/brave-origin|g" \
              -e 's|^Name=Brave Origin$|Name=Brave (real me, no VPN)|' "$src" > "$f"
        done
      '';
    };
in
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
    brave-real-me # Brave outside the VPN, see the let block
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
  ];
}
