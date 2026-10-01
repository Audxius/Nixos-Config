# communication/default.nix — "phone mode" user for wither.
#
# Toggled from features.nix (`snow toggle communication`). When it's off this folder
# is never imported: no user, no packages, no Hyprland session for it.
{ config, lib, pkgs, ... }:

let
  # ---------------------------------------------------------------------------
  # Messenger
  # messenger.com is gone (redirects to facebook.com/messages since Apr 2026),
  # so this is facebook.com/messages in a Chromium app window plus a tiny
  # extension that hides the Facebook top bar and bounces any non-Messenger
  # page (feed, reels, marketplace…) back to /messages. Login/2FA pages allowed.
  # ---------------------------------------------------------------------------
  messengerExt = pkgs.linkFarm "messenger-only-ext" [
    {
      name = "manifest.json";
      path = pkgs.writeText "manifest.json" (builtins.toJSON {
        manifest_version = 3;
        name = "Messenger only";
        version = "1.0";
        content_scripts = [{
          matches = [ "https://www.facebook.com/*" ];
          css = [ "style.css" ];
          js = [ "lock.js" ];
          run_at = "document_start";
        }];
      });
    }
    {
      name = "style.css";
      path = pkgs.writeText "style.css" ''
        div[role="banner"] { display: none !important; }
        :root { --header-height: 0px !important; }
      '';
    }
    {
      name = "lock.js";
      path = pkgs.writeText "lock.js" ''
        const allowed = /^\/(messages|login|checkpoint|two_step_verification|recover|auth_platform)/;
        const check = () => {
          if (!allowed.test(location.pathname)) location.replace("/messages/");
        };
        check();
        setInterval(check, 500);
      '';
    }
  ];

  # Each instance gets its own profile dir → own cookies → own account.
  # Chromium itself is NOT put on the user's PATH — only these wrappers are.
  mkMessenger = name: pkgs.writeShellScriptBin name ''
    exec ${lib.getExe pkgs.chromium} \
      --user-data-dir="$HOME/.local/share/${name}" \
      --app=https://www.facebook.com/messages/ \
      --force-dark-mode \
      --load-extension=${messengerExt} \
      --disable-features=DisableLoadExtensionCommandLineSwitch \
      --no-first-run \
      --ozone-platform-hint=auto \
      "$@"
  '';

  messenger1 = mkMessenger "messenger-1";
  messenger2 = mkMessenger "messenger-2";

  # Signal and Ente start at the same moment as the wallet and lose the race,
  # so their wrappers wait (max ~15s) for the Secret Service to appear on D-Bus.
  # `exec` keeps the same PID, so Hyprland's per-launch workspace rule still applies.
  waitForWallet = ''
    for _ in $(seq 30); do
      ${pkgs.systemd}/bin/busctl --user status org.freedesktop.secrets >/dev/null 2>&1 && break
      sleep 0.5
    done
  '';

  # Signal must be told to use KWallet — under Hyprland Electron can't detect KDE.
  signal = pkgs.writeShellScriptBin "signal" ''
    ${waitForWallet}
    exec ${lib.getExe pkgs.signal-desktop} --password-store=kwallet6 "$@"
  '';

  ente = pkgs.writeShellScriptBin "ente" ''
    ${waitForWallet}
    exec ${lib.getExe pkgs.ente-auth} "$@"
  '';

  swaync-client = lib.getExe' pkgs.swaynotificationcenter "swaync-client";
  brightnessctl = lib.getExe pkgs.brightnessctl;
  # On-screen popup for volume / mute changes (it also does the change itself)
  swayosd-client = lib.getExe' pkgs.swayosd "swayosd-client";

  # ---------------------------------------------------------------------------
  # ly: this user always gets Hyprland. ly runs `<setup_cmd> <session Exec>`
  # as the logged-in user; for communication we throw away whatever session
  # was picked and start Hyprland instead (env fixed up too, since ly already
  # exported the picked session's XDG_* values). Everyone else: unchanged.
  # ---------------------------------------------------------------------------
  dm = config.services.displayManager;
  lySetup = pkgs.writeShellScript "ly-setup" ''
    if [ "$(${pkgs.coreutils}/bin/id -un)" = communication ]; then
      export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=Hyprland XDG_SESSION_DESKTOP=Hyprland
      exec ${dm.sessionData.wrapper} $(${pkgs.gnused}/bin/sed -n 's/^Exec=//p' \
        ${dm.sessionData.desktops}/share/wayland-sessions/hyprland.desktop)
    fi
    exec ${dm.sessionData.wrapper} "$@"
  '';

  # ly remembers each user's session as a *position* in its list (not a name),
  # and the label drifts whenever you scroll. Before ly starts, pin
  # communication's saved position to Hyprland so the greeter shows Hyprland.
  # Position = order ly reads the sessions dir in (unsorted readdir, same as
  # `ls -U`), shifted by one when ly's "shell" entry is on (it's listed first).
  # xinitrc is hidden in configuration.nix, so nothing else comes before.
  lyShellOffset = if (config.services.displayManager.ly.settings.shell or true) then 1 else 0;
  lyPinSession = pkgs.writeShellScript "ly-pin-communication" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.gnugrep pkgs.gnused ]}
    save=/etc/ly/save.txt
    # No save file yet: let ly create it on first login (it fills in every user)
    [ -f "$save" ] || exit 0
    idx=$(ls -U ${config.services.displayManager.ly.settings.waylandsessions} \
      | grep '\.desktop$' | grep -n -x 'hyprland.desktop' | cut -d: -f1)
    [ -n "$idx" ] || exit 0
    idx=$((idx - 1 + ${toString lyShellOffset}))
    if grep -q '^communication:' "$save"; then
      sed -i "s/^communication:.*/communication:$idx/" "$save"
    else
      echo "communication:$idx" >> "$save"
    fi
  '';

  # ---------------------------------------------------------------------------
  # Home screen = workspace 10: no windows, just the notification panel.
  # This watches Hyprland's event socket: entering Home opens the panel,
  # leaving it closes the panel. Also drops you on Home right after login.
  # ---------------------------------------------------------------------------
  homeWorkspace = "10";

  homeWatcher = pkgs.writeShellScript "home-watcher" ''
    sock="$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock"

    # Wait (max ~10s) for swaync to be up, then land on Home
    for _ in $(seq 20); do
      ${swaync-client} -c >/dev/null 2>&1 && break
      sleep 0.5
    done
    (sleep 0.5; hyprctl dispatch workspace ${homeWorkspace} >/dev/null) &

    ${lib.getExe pkgs.socat} -U - UNIX-CONNECT:"$sock" | while read -r line; do
      case "$line" in
        "workspacev2>>${homeWorkspace},"*) ${swaync-client} -op -sw ;;
        "workspacev2>>"*)                  ${swaync-client} -cp -sw ;;
      esac
    done
  '';
in
{
  # The session runs on Hyprland: Hyprland itself, default session, portal +
  # dconf + Qt dark mode. (./caelestia imports the same file — applied once.)
  imports = [ ../shared/hyprland.nix ];

  # Qt theme plugins for this user's dark Qt apps (Telegram, WhatsApp/zapzap).
  # Installed system-wide exactly like NixOS's `qt` module did, but INERT:
  # nothing selects them except the `env` lines in this user's Hyprland config
  # below. (The `qt` module also exported QT_QPA_PLATFORMTHEME/QT_STYLE_OVERRIDE
  # to every session — that part broke Plasma and is gone.)
  environment.systemPackages = with pkgs; [
    qgnomeplatform
    qgnomeplatform-qt6
    adwaita-qt
    adwaita-qt6
  ];

  # Force Hyprland for this user at login, whatever ly has selected.
  services.displayManager.ly.settings.setup_cmd = "${lySetup}";
  # …and make the greeter show Hyprland for it on every boot.
  systemd.services.display-manager.preStart = "${lyPinSession}";

  users.users.communication = {
    isNormalUser = true;
    description = "Communication";
    extraGroups = [ ]; # no wheel, no networkmanager
    initialPassword = "changeme";
  };

  home-manager.users.communication = { pkgs, config, ... }: {
    # Reuse your existing Discord setup (nixcord + Equicord, same plugins)
    imports = [ ../home/nixcord.nix ];

    # Dark GTK + portal color-scheme for this user (waybar, swaync, GTK4,
    # Chromium/Electron via the gtk portal). Qt is in the Hyprland env below.
    gtk = {
      enable = true;
      theme = {
        name = "Adwaita-dark";
        package = pkgs.gnome-themes-extra;
      };
      colorScheme = "dark"; # settings.ini prefer-dark + dconf color-scheme
      gtk4.theme = config.gtk.theme; # keep current behaviour, silences the HM notice
    };

    home.stateVersion = "25.11"; # set to the same value your main user uses

    home.packages = [
      pkgs.swaynotificationcenter
      messenger1
      messenger2
      pkgs.telegram-desktop
      signal
      pkgs.zapzap # WhatsApp
      ente
    ];

    # Notification daemon + notification center.
    # Started from Hyprland's exec-once (not a systemd user service), same as the bar.
    xdg.configFile."swaync/config.json".text = builtins.toJSON {
      positionX = "right";
      positionY = "top";
      control-center-width = 420;
      notification-window-width = 400;
      timeout = 8;
      timeout-low = 4;
      timeout-critical = 0;
      # Keep the panel open on Home even after clearing everything
      hide-on-clear = false;
      widgets = [ "title" "dnd" "notifications" ];
    };

    # Top bar: Home, app tabs, clock, notifications, logout + power buttons.
    # No tray — every app already has its own tab.
    programs.waybar = {
      enable = true;
      systemd.enable = false;
      settings.main = {
        layer = "top";
        position = "top";
        height = 30;
        modules-left = [ "custom/home" "hyprland/workspaces" ];
        modules-center = [ "clock" ];
        modules-right = [ "custom/notifications" "custom/logout" "custom/power" ];

        "custom/home" = {
          format = "Home";
          tooltip = false;
          on-click = "hyprctl dispatch workspace ${homeWorkspace}";
        };

        "hyprland/workspaces" = {
          format = "{icon}";
          persistent-workspaces."*" = 7;
          ignore-workspaces = [ homeWorkspace ];
          format-icons = {
            "1" = "Messenger 1";
            "2" = "Messenger 2";
            "3" = "Telegram";
            "4" = "Discord";
            "5" = "Signal";
            "6" = "WhatsApp";
            "7" = "Ente";
          };
        };

        clock = {
          format = "{:%H:%M}";
          tooltip-format = "{:%A, %d %B %Y}";
        };

        "custom/notifications" = {
          exec = "${swaync-client} -swb";
          return-type = "json";
          format = "{icon}";
          format-icons = {
            none = "Notifications";
            notification = "Notifications •";
            dnd-none = "DND";
            dnd-notification = "DND •";
          };
          on-click = "${swaync-client} -t -sw";
          on-click-right = "${swaync-client} -d -sw";
          escape = true;
        };

        "custom/logout" = {
          format = "Log out";
          tooltip = false;
          on-click = "hyprctl dispatch exit";
        };

        "custom/power" = {
          format = "Power off";
          tooltip = false;
          on-click = "systemctl poweroff";
        };
      };
      style = ''
        * {
          font-size: 13px;
          border: none;
          border-radius: 0;
          min-height: 0;
        }
        window#waybar {
          background: #1e1e2e;
          color: #cdd6f4;
        }
        #custom-home {
          padding: 0 12px;
          background: #313244;
        }
        #workspaces button {
          padding: 0 10px;
          color: #a6adc8;
        }
        #workspaces button.active {
          color: #1e1e2e;
          background: #89b4fa;
        }
        #clock, #custom-notifications, #custom-logout, #custom-power {
          padding: 0 10px;
        }
        #custom-logout { background: #45475a; }
        #custom-power { background: #f38ba8; color: #1e1e2e; }
      '';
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

        # Dark Qt apps — set for THIS session only, inherited by everything
        # started from exec-once. Never system-wide: that broke Plasma.
        env = [
          "QT_QPA_PLATFORMTHEME,gnome"
          "QT_STYLE_OVERRIDE,adwaita-dark"
        ];

        # Discord forks on startup, so the per-launch exec rule can't track it —
        # match its window class instead.
        windowrule = [
          "match:class ^(discord)$, workspace 4 silent"
        ];

        exec-once = [
          # Hands the ly/PAM login secret to kwalletd6 so the wallet opens silently.
          # This is what Plasma runs at login; Hyprland doesn't do it on its own.
          "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init"

          # Bar + notification daemon + Home screen behaviour
          "${lib.getExe pkgs.waybar}"
          "${lib.getExe' pkgs.swaynotificationcenter "swaync"}"
          "${homeWatcher}"

          # Volume popup daemon (swayosd-client in the binds talks to this)
          "${lib.getExe' pkgs.swayosd "swayosd-server"}"

          # Always on: block idle + sleep for as long as this session runs.
          # Hyprland itself never blanks the screen (no hypridle here); this
          # stops logind / anything else from idling or suspending the machine.
          "${pkgs.systemd}/bin/systemd-inhibit --what=idle:sleep --mode=block --who=communication --why='phone mode, always on' ${pkgs.coreutils}/bin/sleep infinity"

          "[workspace 1 silent] ${lib.getExe messenger1}"
          "[workspace 2 silent] ${lib.getExe messenger2}"
          "[workspace 3 silent] ${lib.getExe pkgs.telegram-desktop}"
          "discord"
          "[workspace 5 silent] ${lib.getExe signal}"
          "[workspace 6 silent] ${lib.getExe pkgs.zapzap}"
          "[workspace 7 silent] ${lib.getExe ente}"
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
          "$mod, 0, workspace, ${homeWorkspace}"
          "$mod, 1, workspace, 1"
          "$mod, 2, workspace, 2"
          "$mod, 3, workspace, 3"
          "$mod, 4, workspace, 4"
          "$mod, 5, workspace, 5"
          "$mod, 6, workspace, 6"
          "$mod, 7, workspace, 7"
          "$mod, Tab, workspace, e+1"
          "$mod SHIFT, Tab, workspace, e-1"
          "$mod, N, exec, ${swaync-client} -t -sw"
          "$mod SHIFT, N, exec, ${swaync-client} -d -sw"
          "$mod SHIFT, E, exit"
        ];

        # Volume + brightness keys. l = work on lock screen, e = repeat when held.
        # Volume goes through swayosd so you get a popup (5% steps, capped at
        # 100%). Brightness stays on brightnessctl (via logind, no extra groups).
        bindel = [
          ", XF86AudioRaiseVolume, exec, ${swayosd-client} --output-volume +5 --max-volume 100"
          ", XF86AudioLowerVolume, exec, ${swayosd-client} --output-volume -5 --max-volume 100"
          ", XF86MonBrightnessUp, exec, ${brightnessctl} -e4 -n2 set 5%+"
          ", XF86MonBrightnessDown, exec, ${brightnessctl} -e4 -n2 set 5%-"
        ];
        bindl = [
          ", XF86AudioMute, exec, ${swayosd-client} --output-volume mute-toggle"
          ", XF86AudioMicMute, exec, ${swayosd-client} --input-volume mute-toggle"
        ];
      };
    };
  };
}
