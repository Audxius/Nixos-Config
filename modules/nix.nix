# Nix itself: flakes, store cleanup, unfree packages, locale basics.
{ pkgs, ... }:

{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.warn-dirty = false;
  nix.settings.auto-optimise-store = true;   # dedupe identical store files via hardlinks

  # keep 2 weeks of rollback, collect garbage weekly
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  # Build fixes for packages the latest nixpkgs broke (each says when it can go)
  nixpkgs.overlays = [ (import ../overlays/fixes.nix) ];

  # cache.nixos.org never builds unfree packages, so things like modrinth-app
  # used to compile from source on every update. nix-community's cache has
  # them prebuilt.
  nix.settings = {
    extra-substituters = [ "https://nix-community.cachix.org" ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  time.timeZone = "Europe/Vilnius";
  i18n.defaultLocale = "en_US.UTF-8";

  environment.systemPackages = with pkgs; [
    vim
  ];
}
