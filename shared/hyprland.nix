# shared/hyprland.nix — system-side Hyprland bits both Hyprland features need.
#
# Imported by ./caelestia and ./communication. The module system imports a file
# only once even when both import it, and when both features are off nothing
# imports it — so Hyprland isn't in the system at all.
#
# RULE: nothing in here may change the environment of OTHER sessions.
# Never put `qt.platformTheme` / `qt.style` here (or anywhere system-wide):
# NixOS turns them into global QT_QPA_PLATFORMTHEME / QT_STYLE_OVERRIDE
# (environment.variables → /etc/profile → every ly login, Plasma included),
# and that is what broke Plasma. Theming is set per Hyprland session instead
# (communication/default.nix `env`, caelestia/hyprland.lua `hl.env`).
{ pkgs, lib, ... }:

{
  # Hyprland binary, the session entry ly shows, and its portal.
  programs.hyprland.enable = true;

  # Plasma stays the default session.
  services.displayManager.defaultSession = lib.mkForce "plasma";

  # The gtk portal answers "dark or light?" (color-scheme, read from dconf)
  # inside Hyprland sessions. Plasma's module already enables both of these —
  # restated so Hyprland still works if Plasma is ever removed. Neither one
  # touches Plasma: Plasma uses its own KDE portal.
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  programs.dconf.enable = true;
}
