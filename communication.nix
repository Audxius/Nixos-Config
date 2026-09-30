# communication.nix — "phone mode" user for wither
# Import from your wither host config alongside your existing modules.
{ config, lib, pkgs, ... }:

let
  # Messenger: messenger.com was retired in April 2026 and Caprine depended on it,
  # so this wraps facebook.com/messages in a chromeless Chromium app window.
  # Each instance gets its own profile dir, so each stays logged into its own account.
  # Chromium itself is NOT put on the user's PATH — only these wrappers are.
  mkMessenger = name: pkgs.writeShellScriptBin name ''
    exec ${lib.getExe pkgs.chromium} \
      --user-data-dir="$HOME/.local/share/${name}" \
      --app=https://www.facebook.com/messages \
      --no-first-run \
      --ozone-platform-hint=auto \
      "$@"
  '';

  messenger1 = mkMessenger "messenger-1";
  messenger2 = mkMessenger "messenger-2";

  swaync-client = lib.getExe' pkgs.swaynotificationcenter "swaync-client";
in
{
  users.users.communication = {
    isNormalUser = true;
    description = "Communication";
    extraGroups = [ ]; # no wheel, no networkmanager
    initialPassword = "changeme"; # run `passwd communication` after first switch
  };

  home-manager.users.communication = { pkgs, ... }: {
    home.stateVersion = "25.11"; # set to the same value your main user uses

    home.packages = [
      messenger1
      messenger2
      pkgs.telegram-desktop
      pkgs.vesktop # Discord
      pkgs.zapzap # WhatsApp
      pkgs.ente-auth
    ];

    # Notification daemon + notification center (history panel, DND toggle).
    # Runs as a systemd user service tied to the Hyprland session.
    services.swaync = {
      enable = true;
      settings = {
        positionX = "right";
        positionY = "top";
        control-center-width = 420;
        notification-window-width = 400;
        timeout = 8;
        timeout-low = 4;
        timeout-critical = 0;
        hide-on-clear = true;
        widgets = [ "title" "dnd" "notifications" ];
      };
    };

    wayland.windowManager.hyprland = {
      enable = true;
      # Use the Hyprland from the NixOS module (programs.hyprland) you already have
      package = null;
      portalPackage = null;

      settings = {
        # Copy your monitor + NVIDIA env lines from your own Hyprland config here,
        # they are per-user and won't carry over automatically.
        monitor = [ ",preferred,auto,1" ];

        # One app per workspace, like switching apps on a phone
        exec-once = [
          "[workspace 1 silent] ${lib.getExe messenger1}"
          "[workspace 2 silent] ${lib.getExe messenger2}"
          "[workspace 3 silent] ${lib.getExe pkgs.telegram-desktop}"
          "[workspace 4 silent] ${lib.getExe pkgs.vesktop}"
          "[workspace 5 silent] ${lib.getExe pkgs.zapzap}"
          "[workspace 6 silent] ${lib.getExe pkgs.ente-auth}"
        ];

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

        # Deliberately no terminal, no launcher, no killactive
        "$mod" = "SUPER";
        bind = [
          "$mod, 1, workspace, 1"
          "$mod, 2, workspace, 2"
          "$mod, 3, workspace, 3"
          "$mod, 4, workspace, 4"
          "$mod, 5, workspace, 5"
          "$mod, 6, workspace, 6"
          "$mod, Tab, workspace, e+1"
          "$mod SHIFT, Tab, workspace, e-1"
          "$mod, N, exec, ${swaync-client} -t -sw"
          "$mod SHIFT, N, exec, ${swaync-client} -d -sw"
          "$mod SHIFT, E, exit"
        ];
      };
    };
  };
}
