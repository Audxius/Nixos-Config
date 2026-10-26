# Windows 7 Aero look for the normal Plasma session: AeroThemePlasma's theme
# packages, installed directly (not its module, which adds a separate
# "aeroshell" session). Applied in home/desktop/plasma.nix.
{ inputs, pkgs, ... }:

let
  atp = inputs.aerothemeplasma-nix.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  environment.systemPackages = with atp; [
    # Plasma style, colours, icons, cursor, sounds, Alt+Tab switcher
    seven-black color-scheme icons cursors sounds thumbnail-aero
    # Window frames + KWin effects (glass blur, peek, snap, animations)
    smod smodglow smodsnap smodpeekeffect smodpeekscript kwin-shared-data
    aeroglassblur aeroglide launchfeedback fadingpopupsaero squashaero dimscreenaero
  ];

  fonts.packages = [ atp.segoe-ui ];
}
