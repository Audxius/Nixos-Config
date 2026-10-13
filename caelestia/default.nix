# caelestia/default.nix — caelestia shell (on Hyprland) for audxius.
#
# Toggled from features.nix (`snow toggle caelestia`); only applied while
# `hyprland` is on too (see flake.nix). When it's off this folder is
# never imported, so nothing here — not even the caelestia-shell flake input —
# gets evaluated or downloaded. Plasma stays the default session either way.
{ ... }:

{
  # Hyprland itself comes from ./hyprland (the `hyprland` feature).

  # All the user-side stuff: Hyprland config, caelestia settings, packages.
  # Merges with `users.audxius = import ../home-manager.nix` in configuration.nix.
  home-manager.users.audxius.imports = [ ./home.nix ];
}
