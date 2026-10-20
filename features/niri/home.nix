# features/niri/home.nix — home-manager side of the Niri feature.
#
# config.kdl is niri's stock v26.04 config (waybar autostart removed, kitty
# instead of alacritty). It's a `lines` option, so other features can append to
# it (noctalia adds an include) without touching this file.
{ config, lib, pkgs, ... }:

let
  autoWidth = pkgs.writeShellApplication {
    name = "niri-auto-width";
    runtimeInputs = [ pkgs.jq pkgs.niri ];
    text = builtins.readFile ./auto-width.sh;
  };

  # Window rules niri-auto-width rewrites at runtime (see auto-width.sh).
  tilingRules = "${config.xdg.stateHome}/niri/tiling.kdl";
in
{
  home.packages = [
    pkgs.fuzzel
  ];

  xdg.configFile."niri/config.kdl".text = lib.mkMerge [
    (builtins.readFile ./config.kdl)

    # Qt only loads KDE's platform theme when XDG_CURRENT_DESKTOP=KDE, so under
    # niri Dolphin & co. ignore kdeglobals (Breeze Dark) and fall back to light.
    ''

      environment {
          QT_QPA_PLATFORMTHEME "kde"
      }
    ''

    # Godot's dialogs (Project Settings, file pickers, …) share the editor's
    # app-id, so float everything but the editor ("… - Godot Engine") and
    # project manager ("Godot Engine - Project Manager") main windows.
    ''

      window-rule {
          match app-id=r#"^org\.godotengine\."#
          exclude title="Godot Engine"
          exclude title="^$"
          open-floating true
      }
    ''

    # kitty/Dolphin open-maximized rule, toggled by niri-auto-width. Last, so it
    # wins over the rules above.
    ''

      include "${tilingRules}"
    ''
  ];

  # niri refuses a config whose include is missing, so make sure it exists
  # before niri starts. It starts out in "empty workspace" mode.
  home.activation.niriTilingRules = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${tilingRules}" ]; then
      run mkdir -p "$(dirname "${tilingRules}")"
      run cp --no-preserve=mode ${./tiling-empty.kdl} "${tilingRules}"
    fi
  '';

  # Dolphin, like kitty (remember_window_size = no in home/kitty.nix), must not
  # restore its last size: once niri opens one maximized it saves that and the
  # next window would open maximized too instead of tiling. Lock its window
  # state read-only (KConfig [\$i]) and drop the saved maximized flag.
  home.activation.dolphinNoWindowState = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    f="${config.xdg.stateHome}/dolphinstaterc"
    if [ ! -e "$f" ]; then
      run mkdir -p "$(dirname "$f")"
      printf '[State][$i]\n' > "$f"
    else
      run sed -i -e 's/^\[State\]$/[State][$i]/' -e '/Window-Maximized/d' "$f"
    fi
  '';

  # kitty and Dolphin: alone = maximized, else 50/50 with the focused window;
  # Godot opens maximized (see auto-width.sh).
  systemd.user.services.niri-auto-width = {
    Unit = {
      Description = "Per-app window sizing for niri";
      StartLimitIntervalSec = 0; # never give up restarting
      PartOf = [ "niri.service" ];
      After = [ "niri.service" ];
    };
    Service = {
      ExecStart = lib.getExe autoWidth;
      Environment = [
        "NIRI_TILING_RULES=${tilingRules}"
        "NIRI_TILING_EMPTY=${./tiling-empty.kdl}"
      ];
      Restart = "always";
      RestartSec = 1;
    };
    Install.WantedBy = [ "niri.service" ];
  };

  # After a Plasma session, the desktop portal can come back up still thinking
  # it's in KDE and tell apps to use light mode (Zen starting light). Restart it
  # once niri's session environment is in place so it answers for niri.
  systemd.user.services.niri-portal-reset = {
    Unit = {
      Description = "Restart the desktop portal for the niri session";
      PartOf = [ "niri.service" ];
      After = [ "niri.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.systemd}/bin/systemctl --user try-restart xdg-desktop-portal.service";
    };
    Install.WantedBy = [ "niri.service" ];
  };
}
