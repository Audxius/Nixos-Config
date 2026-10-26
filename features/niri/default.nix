# niri compositor, as an extra login session next to Plasma
{ pkgs, ... }:

{
  programs.niri.enable = true;

  # X11 apps (Steam, games): niri starts it on demand
  environment.systemPackages = [ pkgs.xwayland-satellite ];

  # niri can't bind a bare Super, so keyd makes a Super tap also send F16
  # (= XF86Launch7, the launcher in noctalia). Holding Super is still Super.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main.leftmeta = "overloadt2(meta, macro(leftmeta f16), 200)";
    };
  };

  # KDE's push-notification relay also starts under niri; keep it to Plasma
  systemd.user.services.kunifiedpush-distributor.unitConfig.ConditionEnvironment =
    "XDG_CURRENT_DESKTOP=KDE";

  home-manager.users.audxius.xdg.configFile."niri/config.kdl".text =
    builtins.readFile ./config.kdl;
}
