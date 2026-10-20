# features/communication/hyprland.nix — the communication session on Hyprland.
#
# Used when the `hyprland` feature is on (see ./default.nix). `comm` is the
# shared bits from ./default.nix (apps, autostart, Home panel, key commands).
comm:
{ lib, pkgs, ... }:

let
  inherit (comm) swaync-client swayosd-client brightnessOsd;

  # Home screen = workspace 10 (apps are 1…7).
  homeWorkspace = "10";

  # Watches Hyprland's event socket: entering Home opens the panel, leaving it
  # closes the panel. Also drops you on Home right after login.
  homeWatcher = pkgs.writeShellScript "home-watcher" ''
    sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

    ${comm.homePanel}

    (sleep 0.5; hyprctl dispatch workspace ${homeWorkspace} >/dev/null) &

    # Entering Home opens the panel, leaving it closes it.
    ${lib.getExe pkgs.socat} -U - UNIX-CONNECT:"$sock" | while read -r line; do
      case "$line" in
        "workspacev2>>${homeWorkspace},"*) ${comm.enterHome} ;;
        "workspacev2>>"*)                  ${comm.leaveHome} ;;
      esac
    done
  '';
in
{
  programs.waybar.settings.main = {
    modules-left = [ "custom/home" "hyprland/workspaces" ];

    "custom/home".on-click = "hyprctl dispatch workspace ${homeWorkspace}";

    "hyprland/workspaces" = {
      format = "{icon}";
      persistent-workspaces."*" = builtins.length comm.apps;
      ignore-workspaces = [ homeWorkspace ];
      # "1" = "Messenger 1"; "2" = "Messenger 2"; …
      format-icons = builtins.listToAttrs
        (lib.imap1 (i: app: lib.nameValuePair (toString i) app.label) comm.apps);
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "hyprlang";
    # Use the Hyprland from the NixOS module (programs.hyprland) you already have
    package = null;
    portalPackage = null;

    settings = {
      # Copy your monitor + NVIDIA env lines from your own Hyprland config here,
      # they are per-user and won't carry over automatically.
      monitor = [ ",preferred,auto,1" ];

      # Ctrl+Alt+F1…F12 would switch to a text console where you could log
      # in as audxius. srvrkeys:none stops the keyboard layout producing
      # those console-switch keys, so Hyprland never sees them.
      input.kb_options = "srvrkeys:none";

      # Dark Qt apps — set for THIS session only, inherited by everything
      # started from exec-once. Never system-wide: that broke Plasma.
      env = [
        "QT_QPA_PLATFORMTHEME,gnome"
        "QT_STYLE_OVERRIDE,adwaita-dark"
      ];

      # Apps that fork on startup (Discord) can't be tracked by the per-launch
      # exec rule — match their window class instead.
      windowrule = lib.concatLists (lib.imap1
        (i: app: lib.optional (app ? class)
          "match:class ^(${app.class})$, workspace ${toString i} silent")
        comm.apps);

      exec-once =
        comm.autostart
        # Home screen behaviour
        ++ [ "${homeWatcher}" ]
        # Each app silently onto its own workspace (1…7)
        ++ lib.imap1
          (i: app: if app ? class then app.exe else "[workspace ${toString i} silent] ${app.exe}")
          comm.apps;

      general = {
        layout = "dwindle";
        gaps_in = 0;
        gaps_out = 0;
        border_size = 0;
      };

      decoration.rounding = 0;
      animations.enabled = false;

      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        force_default_wallpaper = 0;
      };

      # Deliberately no terminal, no launcher, no killactive — and no way
      # out of the session: no logout bind, no logout button, and no
      # Ctrl+Alt+F-key console switching (input above). Leaving means
      # rebooting. That friction is the point.
      "$mod" = "SUPER";
      # Home button: tap Super on its own (fires on release, and not when
      # Super was used in a combo like Super+1). Super+0 still works too.
      bindr = [ "$mod, Super_L, workspace, ${homeWorkspace}" ];

      bind = [
        "$mod, 0, workspace, ${homeWorkspace}"
      ]
      ++ lib.imap1 (i: _: "$mod, ${toString i}, workspace, ${toString i}") comm.apps
      ++ [
        "$mod, Tab, workspace, e+1"
        "$mod SHIFT, Tab, workspace, e-1"
        "$mod, N, exec, ${swaync-client} -t -sw"
        "$mod SHIFT, N, exec, ${swaync-client} -d -sw"
      ];

      # Volume + brightness keys. l = work on lock screen, e = repeat when held.
      # Both show a swayosd popup. Volume: swayosd does the change (5% steps,
      # capped at 100%). Brightness: brightnessctl does the change (via
      # logind, no extra groups), brightnessOsd then shows the level.
      bindel = [
        ", XF86AudioRaiseVolume, exec, ${swayosd-client} --output-volume +5 --max-volume 100"
        ", XF86AudioLowerVolume, exec, ${swayosd-client} --output-volume -5 --max-volume 100"
        ", XF86MonBrightnessUp, exec, ${brightnessOsd} 5%+"
        ", XF86MonBrightnessDown, exec, ${brightnessOsd} 5%-"
      ];
      bindl = [
        ", XF86AudioMute, exec, ${swayosd-client} --output-volume mute-toggle"
        ", XF86AudioMicMute, exec, ${swayosd-client} --input-volume mute-toggle"
      ];
    };
  };
}
