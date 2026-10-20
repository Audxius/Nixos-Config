# Steam, plus what Unity / other downloaded binaries need to run on NixOS.
{ pkgs, ... }:

{
  programs.steam.enable = true;

  # Unity Hub's .NET children need invariant globalization (see the overlay)
  nixpkgs.overlays = [ (import ../overlays/unityhub.nix) ];

  # Lets prebuilt (non-Nix) binaries find common libraries
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # runtime libs the forked Unity worker needs on the host side
    stdenv.cc.cc.lib
    zlib
    glib
    libGL
    libx11
    libxcursor
    libxrandr
    libxi
    icu
    openssl
    expat
    nspr
    nss
  ];
}
