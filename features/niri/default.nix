# features/niri/default.nix — Niri compositor feature.
#
# Toggled from features.nix (`snow toggle niri`).
{ pkgs, ... }:

{
  programs.niri.enable = true;
  home-manager.users.audxius.imports = [ ./home.nix ];

  # niri has no built-in X server; it starts xwayland-satellite on demand when
  # it's on PATH and sets DISPLAY. Without it X11-only apps (Steam, games)
  # fail with "Unable to open a connection to X".
  environment.systemPackages = [ pkgs.xwayland-satellite ];

  # Niri can't bind a bare modifier, so keyd turns a quick Super tap into
  # Super-tap + F16, which xkb turns into XF86Launch7 (bound in
  # noctalia/home.nix). Holding Super still
  # acts as Super. Plasma still sees the normal Super tap too, so its
  # tap-Super launcher keeps working.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      # overloadt2: a key tapped during the press (e.g. Fn+F7 = fast Super+P)
      # counts as a hold, so it stays Super instead of opening the launcher.
      settings.main.leftmeta = "overloadt2(meta, macro(leftmeta f16), 200)";
    };
  };
}
