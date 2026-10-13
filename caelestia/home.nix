# caelestia/home.nix — home-manager side of the caelestia feature.
#
# Imported by ./default.nix into home-manager.users.audxius, so it only exists
# when `caelestia = true` in features.nix. `inputs` comes in through
# home-manager.extraSpecialArgs (already set in configuration.nix).
#
# The system-level `programs.hyprland.enable` lives in ../hyprland/default.nix. Here the
# Hyprland *package is null* so home-manager defers to that system package (no
# double install / no version skew) while still owning the config, the systemd
# session target, and autostart wiring.
{ inputs, pkgs, config, lib, ... }:

{
  imports = [
    # Ready-to-use HM module from the flake (already `hm-module.nix self` applied).
    inputs.caelestia-shell.homeManagerModules.default
  ];

  # Dark mode in this Hyprland session:
  #  - GTK3: Breeze-Dark from home/gtk.nix (same as Plasma)
  #  - GTK4/libadwaita, Chromium/Electron, Zen: dconf color-scheme, set in
  #    home/gtk.nix, served by the gtk portal under Hyprland
  #  - Qt: QT_QPA_PLATFORMTHEME=kde via hl.env in ./hyprland.lua — Hyprland
  #    session only, never system-wide (that's what broke Plasma)

  # Hyprland-only helpers. Live here (not home/packages.nix) so they go away
  # with the feature.
  home.packages = with pkgs; [
    grim          # screenshots (caelestia screenshot)
    slurp         # region select for screenshots
    swappy        # screenshot annotate
    wl-clipboard  # wl-copy / wl-paste
    brightnessctl # brightness keys in hyprland.lua
  ];

  #############################################################################
  ## Hyprland (user config + session wiring, binary comes from the system)   ##
  #############################################################################
  wayland.windowManager.hyprland = {
    enable = true;

    # Defer to the system Hyprland from configuration.nix instead of installing
    # a second copy here. This is what avoids a version mismatch between the
    # session your greeter launches and the one HM would otherwise build.
    package       = null;
    portalPackage = null;

    # Emit ~/.config/hypr/hyprland.lua (keep your Lua config format).
    configType = "lua";

    # Start hyprland-session.target on launch, which reaches
    # graphical-session.target. The caelestia systemd service (below) binds to
    # that target, so this is what makes caelestia autostart deterministically —
    # it fires the moment the Wayland socket exists, not after config parse.
    systemd.enable = true;

    # Your actual Hyprland config lives in ./hyprland.lua so it
    # stays readable/diffable as Lua. HM prepends its own preamble (package.path
    # setup + the hyprland.start hook that starts the session target), then
    # appends this.
    extraConfig = builtins.readFile ./hyprland.lua;
  };

  #############################################################################
  ## caelestia shell                                                         ##
  #############################################################################
  programs.caelestia = {
    enable = true;

    # The shell itself. The module installs it — no need to list it anywhere else.
    package = inputs.caelestia-shell.packages.${pkgs.stdenv.hostPlatform.system}.default;

    # The `.default` package above is the shell WITHOUT the bundled CLI, so the
    # `caelestia` command isn't on PATH by itself. Enable the standalone CLI
    # package to get it — needed for IPC commands and the launcher keybind
    # (`caelestia shell drawers toggle launcher`).
    cli.enable = true;

    # Keep startup declarative. Bound to hyprland-session.target (started by the
    # Hyprland HM module above), not graphical-session.target, so it only runs in
    # Hyprland and not in Plasma or niri.
    systemd.enable = true;
    systemd.target = "hyprland-session.target";

    # Don't let caelestia theme GTK. With this on (its default) every scheme
    # change rewrites ~/.config/gtk-3.0/gtk.css + gtk-4.0/gtk.css (the latter
    # is home-manager's → "would be clobbered" activation failures) and sets
    # dconf gtk-theme 'adw-gtk3-dark' / icon-theme 'Papirus-*' — neither is
    # installed, and it leaks into Plasma's GTK apps too. GTK stays Breeze-Dark.
    cli.settings.theme.enableGtk = false;

    # Re-eval the Hyprland config after each wallpaper change so the border
    # colours sourced from ~/.config/hypr/scheme/current.lua refresh live.
    # This is a CLI setting (cli.json), not a shell one — it used to sit in
    # shell.json, where it was an unknown option and never ran.
    cli.settings.wallpaper.postHook = "hyprctl reload";

    settings = {
      # ---- Units -----------------------------------------------------------
      # (The old useFahrenheit / useFahrenheitPerformance / useTwelveHourClock
      # booleans were replaced by these enums — the old names were 3 of the
      # "Config loaded with N issues". Values are case-insensitive.)
      services = {
        weatherUnits    = "Celsius";    # Auto | Celsius | Fahrenheit | Kelvin
        sensorUnits     = "Celsius";    # CPU/GPU temps
        clockFormat     = "TwelveHour"; # Auto | TwelveHour | TwentyFourHour
        weatherLocation = "Kaunas";
      };

      # ---- Default apps ----------------------------------------------------
      # Which programs the shell launches for each role (defaults were foot /
      # pwvucontrol / mpv / thunar). Each is a string list.
      general = {
        apps = {
          terminal = [ "kitty" ];
          explorer = [ "dolphin" ];
          # audio    = [ "pwvucontrol" ];   # leave default, or set your own
          # playback = [ "mpv" ];
        };
      };

      # ---- Sidebar ---------------------------------------------------------
      # Reveal the sidebar / notification panel by throwing the mouse into the
      # TOP-right corner (not bottom-right). minHoverThreshold tunes how far down
      # that corner the hover zone reaches — bump it if the hit area feels small.
      sidebar = {
        showOnHover = true;
        # minHoverThreshold = 300;
      };

      utilities = {
        # ---- Toasts --------------------------------------------------------
        # Suppress the "Caps lock enabled/disabled" toast. numLockChanged is the
        # matching toggle for the num-lock toast if you ever want that gone too.
        toasts = {
          capsLockChanged = false;
        };

        # ---- VPN quick toggle ----------------------------------------------
        # The tunnel itself is defined system-side in ../wireguard.nix
        # (networking.wg-quick.interfaces.wg0, autostart = false), with a polkit
        # rule letting audxius start/stop wg-quick-wg0.service without a password.
        # The default wireguard adapter would run `pkexec wg-quick up wg0`, which
        # needs /etc/wireguard/wg0.conf — so connect/disconnect are overridden to
        # drive the systemd unit instead. Status = "wg0" present in `ip link show`.
        #
        # `id` + `selectedProvider` are set explicitly because shell.json is a
        # read-only store symlink: otherwise the shell tries to generate and
        # write back an id itself.
        vpn = {
          enabled = false; # true = auto-connect when the shell starts
          selectedProvider = "wg0";
          provider = [{
            id = "wg0";
            name = "wireguard";
            displayName = "WireGuard";
            interface = "wg0";
            connectCmd = [ "systemctl" "start" "wg-quick-wg0.service" ];
            disconnectCmd = [ "systemctl" "stop" "wg-quick-wg0.service" ];
          }];

        };

        # Positional list — this replaces the whole default, so every toggle you
        # want has to be listed. Only change from defaults: vpn on.
        quickToggles = [
          { id = "wifi";      enabled = true; }
          { id = "bluetooth"; enabled = true; }
          { id = "mic";       enabled = true; }
          { id = "settings";  enabled = true; }
          { id = "gameMode";  enabled = true; }
          { id = "dnd";       enabled = true; }
          { id = "vpn";       enabled = true; }
        ];
      };

      # ---- Bar -------------------------------------------------------------
      # statusIcons is a positional list of { id, enabled }; to change any one you
      # restate the whole list. Here: lockStatus off, kbLayout on. The rest keep
      # their defaults (audio/microphone off, network/bluetooth/battery on).
      bar = {
        statusIcons = [
          { id = "lockStatus"; enabled = false; }
          { id = "audio";      enabled = false; }
          { id = "microphone"; enabled = false; }
          { id = "kbLayout";   enabled = true;  }
          { id = "network";    enabled = true;  }
          { id = "bluetooth";  enabled = true;  }
          { id = "battery";    enabled = true;  }
        ];
      };

      # ---- Assets ----------------------------------------------------------
      # wallpaperDir: where the launcher looks for wallpapers (default was
      # ~/Pictures/Wallpapers). sessionGif defaults to the kurukuru anime loop;
      # repointed at the neutral bundled dino. bongocat left as-is per your edit.
      # `root:/` = package assets.
      paths = {
        wallpaperDir = "/etc/nixos/wallpapers";
        sessionGif   = "root:/assets/dino.png";
        mediaGif     = "root:/assets/bongocat.gif";
      };
    };
  };

  # The user systemd manager can retain stale Hyprland-specific variables after
  # switching sessions, so use the desktop session identity rather than a
  # Hyprland socket variable as the guard.
  systemd.user.services.caelestia.Unit.ConditionEnvironment =
    "XDG_CURRENT_DESKTOP=Hyprland";

  #############################################################################
  ## Default to the dynamic (wallpaper-derived) scheme on a fresh install     ##
  #############################################################################
  # The scheme is mutable runtime state (~/.local/state/caelestia/scheme.json),
  # not a shell.json key, so it can't be set declaratively without freezing your
  # ability to change it at runtime. Instead, seed it once: on a machine with no
  # scheme state yet, pick the first wallpaper in /etc/nixos/wallpapers, set it,
  # then switch the scheme to `dynamic`. `caelestia scheme set -n dynamic`
  # requires a wallpaper to already be set, hence the two-step order.
  #
  # The `[ ! -e "$stateFile" ]` guard means this runs exactly once on a clean
  # system and never overrides schemes/wallpapers you pick later. To re-trigger
  # it (e.g. to reset to default), delete ~/.local/state/caelestia/scheme.json
  # and run a home-manager switch.
  #
  # Note: this leans on caelestia CLI internals (the state path and the
  # wallpaper/scheme subcommands). If a future caelestia version changes those,
  # this hook may need adjusting.
  home.activation.caelestiaDefaultDynamic =
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      stateFile="$HOME/.local/state/caelestia/scheme.json"
      if [ ! -e "$stateFile" ]; then
        cli="${config.programs.caelestia.cli.package}/bin/caelestia"
        seed="$(find /etc/nixos/wallpapers -type f \
          \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) \
          2>/dev/null | sort | head -n1)"
        if [ -n "$seed" ]; then
          run "$cli" wallpaper -f "$seed" || true
          run "$cli" scheme set -n dynamic || true
        fi
      fi
    '';
}
