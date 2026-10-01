# caelestia/default.nix — Hyprland + caelestia shell for audxius.
#
# Toggled from features.nix (`snow toggle caelestia`). When it's off this folder is
# never imported, so nothing here — not even the caelestia-shell flake input —
# gets evaluated or downloaded. Plasma stays the default session either way.
{ ... }:

{
  # Hyprland itself + default session + gtk portal/dconf.
  # (./communication imports the same file — it's only applied once.)
  imports = [ ../shared/hyprland.nix ];

  # All the user-side stuff: Hyprland config, caelestia settings, packages.
  # Merges with `users.audxius = import ../home-manager.nix` in configuration.nix.
  home-manager.users.audxius.imports = [ ./home.nix ];
}
