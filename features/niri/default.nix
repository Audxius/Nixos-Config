# features/niri/default.nix — Niri compositor feature.
#
# Toggled from features.nix (`snow toggle niri`).
{ ... }:

{
  programs.niri.enable = true;
  home-manager.users.audxius.imports = [ ./home.nix ];

  # Niri can't bind a bare modifier, so keyd turns a quick Super tap into
  # Super-tap + F16, which xkb turns into XF86Launch7 (bound in
  # noctalia/home.nix). Holding Super still
  # acts as Super. Plasma and Hyprland still see the normal Super tap too, so
  # their tap-Super launchers keep working.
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
