# features/communication/default.nix — "phone mode" user for wither.
#
# Toggled from features.nix (`snow toggle communication`). When it's off this folder
# is never imported: no user, no packages, no session for it.
#
# The session runs on Hyprland when the `hyprland` feature is on, otherwise on
# niri — same apps, tabs, Home screen and keys on both (./hyprland.nix,
# ./niri.nix). At least one of the two has to be on.
{ config, lib, pkgs, features, ... }:

let
  # ---------------------------------------------------------------------------
  # Messenger
  # messenger.com is gone (redirects to facebook.com/messages since Apr 2026),
  # so this is facebook.com/messages in a Chromium app window, locked down in
  # two layers:
  #  1. Chromium policy (chromiumPolicy below): every real page load of any
  #     facebook.com page outside these paths is blocked by the browser itself,
  #     in any window/tab — doesn't depend on the extension at all.
  #  2. A tiny extension: Facebook switches pages *inside* the app without a
  #     real page load (which policies can't see), so this bounces those back
  #     to /messages and hides the Facebook top bar.
  # Both use this one list, so they can't drift apart.
  # ---------------------------------------------------------------------------
  messengerPaths = [
    "messages"              # chats (incl. /messages/t/…, /messages/e2ee/…)
    "messenger_media"       # photo/video viewer + downloads
    "login"                 # login + /login.php
    "checkpoint"            # security checks
    "two_step_verification" # 2FA
    "two_factor"
    "recover"               # password recovery
    "auth_platform"
    "groupcall"             # voice/video calls open in their own window
    "videocall"
    "calls"
  ];

  messengerExtFiles = pkgs.linkFarm "messenger-only-ext-files" [
    {
      name = "manifest.json";
      path = pkgs.writeText "manifest.json" (builtins.toJSON {
        manifest_version = 3;
        name = "Messenger only";
        version = "1.1";
        content_scripts = [{
          # every Facebook host (www., web., m., …) — www-only let other hosts through
          matches = [ "*://*.facebook.com/*" ];
          css = [ "style.css" ];
          js = [ "lock.js" ];
          run_at = "document_start";
          all_frames = false;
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
        const allowed = /^\/(${lib.concatStringsSep "|" messengerPaths})/;
        const check = () => {
          if (!allowed.test(location.pathname)) location.replace("/messages/");
        };
        check();
        // in-app navigations don't reload the page: re-check on every
        // history change and on a short timer as a fallback
        addEventListener("popstate", check);
        setInterval(check, 250);
      '';
    }
  ];
  # Real files, not symlinks: Chromium refuses extension files that are
  # symlinks pointing outside the extension folder (linkFarm's are), so the
  # manifest loaded but lock.js / style.css silently never ran.
  messengerExt = pkgs.runCommand "messenger-only-ext" { } ''
    cp -rL ${messengerExtFiles} $out
  '';

  # Chromium-only managed policy (/etc/chromium/policies). NOT via
  # programs.chromium: that module writes the same policies for Brave and
  # Google Chrome too, which would lock audxius's Brave out of Facebook.
  # Only communication uses Chromium on this machine.
  chromiumPolicy = {
    # Layer 1 of the lock: block all of facebook.com (every subdomain) …
    URLBlocklist = [ "facebook.com" ];
    # … except the Messenger/login paths (most specific filter wins).
    URLAllowlist = map (path: "facebook.com/${path}") messengerPaths;
    # Notifications: pre-grant the permission so Facebook can actually send
    # them (an app window never shows the "Allow notifications?" prompt).
    NotificationsAllowedForUrls = [ "https://[*.]facebook.com" ];
  };

  # Each instance gets its own profile dir → own cookies → own account.
  # Chromium itself is NOT put on the user's PATH — only these wrappers are.
  mkMessenger = name: pkgs.writeShellScriptBin name ''
    exec ${lib.getExe pkgs.chromium} \
      --user-data-dir="$HOME/.local/share/${name}" \
      --app=https://www.facebook.com/messages/ \
      --force-dark-mode \
      --load-extension=${messengerExt} \
      --no-first-run \
      --ozone-platform-hint=auto \
      --disable-background-timer-throttling \
      --disable-renderer-backgrounding \
      --disable-backgrounding-occluded-windows \
      "$@"
  '';
  # (The three --disable-*backgrounding flags keep a window on another
  # workspace fully awake, so new messages still raise notifications.)

  messenger1 = mkMessenger "messenger-1";
  messenger2 = mkMessenger "messenger-2";

  # Signal and Ente start at the same moment as the wallet and lose the race,
  # so their wrappers wait (max ~15s) for the Secret Service to appear on D-Bus.
  # `exec` keeps the same PID, so the window can still be traced back to this
  # launch (Hyprland's per-launch workspace rule, niri's window placer).
  waitForWallet = ''
    for _ in $(seq 30); do
      ${pkgs.systemd}/bin/busctl --user status org.freedesktop.secrets >/dev/null 2>&1 && break
      sleep 0.5
    done
  '';

  # Signal must be told to use KWallet — under Hyprland/niri Electron can't detect KDE.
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

  # Brightness: brightnessctl does the change (through logind, no extra
  # groups), then swayosd just shows the new level as a popup.
  brightnessOsd = pkgs.writeShellScript "brightness-osd" ''
    ${brightnessctl} -e4 -n2 set "$1" >/dev/null
    # brightnessctl -m → device,class,current,percent,max
    frac=$(${brightnessctl} -m | ${pkgs.gawk}/bin/awk -F, '{ printf "%.2f", $3 / $5 }')
    exec ${swayosd-client} --custom-icon display-brightness-symbolic --custom-progress "$frac"
  '';

  # ---------------------------------------------------------------------------
  # Which compositor this user's session runs on: Hyprland when that feature
  # is on, niri otherwise. Both give the same phone: same apps, same tabs, same
  # Home screen, same keys. Compositor-specific parts live in ./hyprland.nix
  # and ./niri.nix.
  # ---------------------------------------------------------------------------
  compositor = if features.hyprland or false then "hyprland" else "niri";

  # One app per tab, in tab order (Super+1 … Super+7). `ws` is its workspace
  # name under niri (Hyprland just uses the position: 1…7).
  apps = [
    { label = "Messenger 1"; ws = "messenger-1"; exe = lib.getExe messenger1; }
    { label = "Messenger 2"; ws = "messenger-2"; exe = lib.getExe messenger2; }
    { label = "Telegram";    ws = "telegram";    exe = lib.getExe pkgs.telegram-desktop; }
    # Discord forks on startup, so it can't be tracked by the process that was
    # launched — both compositors match its window class/app-id instead.
    { label = "Discord";     ws = "discord";     exe = "discord"; class = "discord"; }
    { label = "Signal";      ws = "signal";      exe = lib.getExe signal; }
    { label = "WhatsApp";    ws = "whatsapp";    exe = lib.getExe pkgs.zapzap; }
    { label = "Ente";        ws = "ente";        exe = lib.getExe ente; }
  ];

  # Started at login on both compositors.
  autostart = [
    # Hands the ly/PAM login secret to kwalletd6 so the wallet opens silently.
    # This is what Plasma runs at login; Hyprland/niri don't do it on their own.
    "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init"

    # Bar + notification daemon
    (lib.getExe pkgs.waybar)
    (lib.getExe' pkgs.swaynotificationcenter "swaync")

    # Volume popup daemon (swayosd-client in the key binds talks to this)
    (lib.getExe' pkgs.swayosd "swayosd-server")

    # Always on: block idle + sleep for as long as this session runs.
    # The compositor itself never blanks the screen (no idle daemon here); this
    # stops logind / anything else from idling or suspending the machine.
    "${pkgs.systemd}/bin/systemd-inhibit --what=idle:sleep --mode=block --who=communication --why='phone mode, always on' ${pkgs.coreutils}/bin/sleep infinity"
  ];

  # ---------------------------------------------------------------------------
  # Home screen: a workspace with no windows, just the notification panel.
  # Each compositor's home watcher opens the panel on entering Home and closes
  # it on leaving; this part (shared) keeps it open while you're there.
  # ---------------------------------------------------------------------------
  onHome = ''"$XDG_RUNTIME_DIR/communication-on-home"''; # exists = you're on Home
  homePanel = ''
    # Wait (max ~10s) for swaync to be up
    for _ in $(seq 20); do
      ${swaync-client} -c >/dev/null 2>&1 && break
      sleep 0.5
    done

    # Keep the panel open 24/7 on Home: whenever it gets closed while you're
    # there (click outside it, the bar button, …), open it straight back up.
    # Restarts the subscription if swaync ever restarts.
    (
      while true; do
        ${swaync-client} -s | while read -r state; do
          case "$state" in
            *'"visible": false'*) [ -e ${onHome} ] && ${swaync-client} -op -sw ;;
          esac
        done
        sleep 1
      done
    ) &
  '';
  enterHome = "touch ${onHome}; ${swaync-client} -op -sw";
  leaveHome = "rm -f ${onHome}; ${swaync-client} -cp -sw";

  # Everything ./hyprland.nix and ./niri.nix need from here.
  comm = {
    inherit apps autostart homePanel enterHome leaveHome
      swaync-client swayosd-client brightnessOsd;
  };

  # ---------------------------------------------------------------------------
  # ly: this user always gets its compositor. ly runs `<setup_cmd> <session
  # Exec>` as the logged-in user; for communication we throw away whatever
  # session was picked and start ours instead (env fixed up too, since ly
  # already exported the picked session's XDG_* values). Everyone else:
  # unchanged.
  # ---------------------------------------------------------------------------
  dm = config.services.displayManager;
  desktopName = if compositor == "hyprland" then "Hyprland" else "niri";
  lySetup = pkgs.writeShellScript "ly-setup" ''
    if [ "$(${pkgs.coreutils}/bin/id -un)" = communication ]; then
      export XDG_SESSION_TYPE=wayland XDG_CURRENT_DESKTOP=${desktopName} XDG_SESSION_DESKTOP=${desktopName}
      exec ${dm.sessionData.wrapper} $(${pkgs.gnused}/bin/sed -n 's/^Exec=//p' \
        ${dm.sessionData.desktops}/share/wayland-sessions/${compositor}.desktop)
    fi
    exec ${dm.sessionData.wrapper} "$@"
  '';

  # ly remembers each user's session as a *position* in its list (not a name),
  # and the label drifts whenever you scroll. Before ly starts, pin
  # communication's saved position to its compositor so the greeter shows it.
  # Position = order ly reads the sessions dir in (unsorted readdir, same as
  # `ls -U`), shifted by one when ly's "shell" entry is on (it's listed first).
  # xinitrc is hidden in modules/ly.nix, so nothing else comes before.
  lyShellOffset = if (config.services.displayManager.ly.settings.shell or true) then 1 else 0;
  lyPinSession = pkgs.writeShellScript "ly-pin-communication" ''
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.gnugrep pkgs.gnused ]}
    save=/etc/ly/save.txt
    # No save file yet: let ly create it on first login (it fills in every user)
    [ -f "$save" ] || exit 0
    idx=$(ls -U ${config.services.displayManager.ly.settings.waylandsessions} \
      | grep '\.desktop$' | grep -n -x '${compositor}.desktop' | cut -d: -f1)
    [ -n "$idx" ] || exit 0
    idx=$((idx - 1 + ${toString lyShellOffset}))
    if grep -q '^communication:' "$save"; then
      sed -i "s/^communication:.*/communication:$idx/" "$save"
    else
      echo "communication:$idx" >> "$save"
    fi
  '';
in
{
  # The session needs a compositor: ./hyprland (preferred) or ./niri.
  assertions = [{
    assertion = (features.hyprland or false) || (features.niri or false);
    message = "communication needs a compositor: turn on hyprland or niri (snow toggle hyprland on / snow toggle niri on).";
  }];

  # Messenger lock + notification permission (see chromiumPolicy above).
  environment.etc."chromium/policies/managed/communication-messenger.json".text =
    builtins.toJSON chromiumPolicy;

  # Qt theme plugins for this user's dark Qt apps (Telegram, WhatsApp/zapzap).
  # Installed system-wide exactly like NixOS's `qt` module did, but INERT:
  # nothing selects them except the env lines in this user's compositor config
  # (./hyprland.nix / ./niri.nix). (The `qt` module also exported
  # QT_QPA_PLATFORMTHEME/QT_STYLE_OVERRIDE to every session — that part broke
  # Plasma and is gone.)
  environment.systemPackages = with pkgs; [
    qgnomeplatform
    qgnomeplatform-qt6
    adwaita-qt
    adwaita-qt6
  ];

  # Force this user's compositor at login, whatever ly has selected.
  services.displayManager.ly.settings.setup_cmd = "${lySetup}";
  # …and make the greeter show it for this user on every boot.
  systemd.services.display-manager.preStart = "${lyPinSession}";

  users.users.communication = {
    isNormalUser = true;
    description = "Communication";
    extraGroups = [ ]; # no wheel, no networkmanager
    initialPassword = "changeme";
  };

  home-manager.users.communication = { pkgs, config, ... }: {
    imports = [
      # Reuse your existing Discord setup (nixcord + Equicord, same plugins)
      ../../home/apps/nixcord.nix
      # Compositor config + its bits of the bar
      (import (if compositor == "hyprland" then ./hyprland.nix else ./niri.nix) comm)
    ];

    # Dark GTK + portal color-scheme for this user (waybar, swaync, GTK4,
    # Chromium/Electron via the gtk portal). Qt is in the compositor env.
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

    # Nothing starts itself here — the compositor launches every app. A
    # leftover ~/.config/autostart/vesktop.desktop (Vesktop isn't installed
    # for this user any more) was crashing at every login, and Discord's own
    # "open on startup" would start a second copy. Hidden=true entries
    # replace those files (the old ones are kept as *.backup).
    home.file = lib.genAttrs
      (map (n: ".config/autostart/${n}.desktop") [ "vesktop" "discord" "discord-stable" ])
      (_: {
        text = ''
          [Desktop Entry]
          Type=Application
          Name=Disabled
          Hidden=true
        '';
      });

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
    # Started by the compositor at login (not a systemd user service), same as the bar.
    xdg.configFile."swaync/config.json".text = builtins.toJSON {
      positionX = "right";
      positionY = "top";
      control-center-width = 420;
      notification-window-width = 400;
      timeout = 8;
      timeout-low = 4;
      timeout-critical = 0;
      # Keep the panel open on Home even after clearing everything,
      # clicking a notification action, or pressing Esc
      hide-on-clear = false;
      hide-on-action = false;
      keyboard-shortcuts = false;
      # Bottom layer: under the bar, so bar clicks still reach the bar while
      # the panel is open (Home has no windows, so the panel stays visible).
      control-center-layer = "bottom";
      widgets = [ "title" "dnd" "notifications" ];
    };

    # Top bar: Home, app tabs, clock + date, notifications. No logout/power
    # buttons and no logout key — leaving this session means rebooting.
    # No tray — every app already has its own tab.
    # (Home button + tabs module: ./hyprland.nix / ./niri.nix.)
    programs.waybar = {
      enable = true;
      systemd.enable = false;
      settings.main = {
        layer = "top";
        position = "top";
        height = 30;
        modules-center = [ "clock" ];
        modules-right = [ "custom/notifications" ];

        "custom/home" = {
          format = "Home";
          tooltip = false;
        };

        clock = {
          format = "{:%a %d %b   %H:%M}";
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
        #clock, #custom-notifications {
          padding: 0 10px;
        }
        #clock {
          font-size: 15px;
          font-weight: bold;
        }
      '';
    };
  };
}
