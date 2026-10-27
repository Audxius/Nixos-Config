# Noctalia shell (bar, launcher, notifications) for the niri session.
#
# This is Noctalia 4 (noctalia-shell). nixpkgs has since dropped it for the
# rewritten Noctalia 5, which doesn't read this setup, so it comes from the
# last nixpkgs it shipped in (the `nixpkgs-noctalia` input in flake.nix),
# with the two Qt 6.12 fixes it needed there (./fixes).
{ inputs, pkgs, ... }:

let
  noctaliaPkgs = import inputs.nixpkgs-noctalia {
    inherit (pkgs.stdenv.hostPlatform) system;
    overlays = [ (import ./fixes) ];
  };
in
{
  nixpkgs.overlays = [ (final: prev: { inherit (noctaliaPkgs) noctalia-shell; }) ];
  home-manager.users.audxius.imports = [ ./home.nix ];
}
