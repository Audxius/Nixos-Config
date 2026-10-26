# Windows 7 / Frutiger Aero desktop: AeroThemePlasma on top of Plasma.
#
# It's its own login session ("AeroThemePlasma" in ly) running a patched
# plasmashell (aeroshell) with the Win7 taskbar, start menu, glass blur,
# Aero Peek/Snap and the SMOD window frames. Plain "Plasma" stays in ly as
# a fallback and shares the same settings.
#
# The user-side bits (colours, icons, fonts, effects) are in
# home/desktop/theme.nix.
{ inputs, lib, pkgs, ... }:

{
  imports = [ inputs.aerothemeplasma-nix.nixosModules.aerothemeplasma-nix ];

  programs.aeroshell = {
    enable = true;
    fonts.segoe.enable = true;
    # Win7-style UAC prompt instead of the KDE password dialog
    polkit.enable = true;
    aerothemeplasma.enable = true;
    # sddm/plymouth themes left off: login is ly, boot stays quiet
  };

  # …but the Aero lock screen takes its background from the SDDM theme's
  # files, and is plain blue without them. Install them without using SDDM.
  environment.systemPackages = [
    inputs.aerothemeplasma-nix.packages.${pkgs.stdenv.hostPlatform.system}.sddm-theme-mod
  ];

  services.displayManager.defaultSession = lib.mkForce "aerothemeplasma";
}
