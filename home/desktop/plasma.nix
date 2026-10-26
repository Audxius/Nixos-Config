{ inputs, ... }:

{
  imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

  programs.plasma = {
    enable = true;
    
    # Start with an empty session
    session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

    # Makes it so numlock is on by default
    input.keyboard.numlockOnStartup = "on";
    
    # Lockscreen wallpaper
    kscreenlocker = {
      appearance.wallpaper = ../../wallpapers/city.jpg;
    };

    # Colors, styles, fonts etc. are in ./theme.nix

    # The wallpaper is picked in Plasma, not set here: plasma-manager
    # re-applies its wallpaper whenever any of its desktop scripts change,
    # which (with the store path changing every rebuild) undid the choice
    # on every rebuild. ../../wallpapers just shows up in the picker
    # (field.jpg: "Green Field Blue Sky Clouds" by Sjgdzn, CC BY-SA 4.0,
    # Wikimedia Commons).
    # ---- Shortcuts: same keys as niri (features/niri/config.kdl) ----
    # Columns map to plain windows: "focus column" = switch window,
    # "move column" = tile the window to that side. Workspaces = desktops.

    kwin.virtualDesktops = { number = 5; rows = 1; };

    hotkeys.commands = {
      "launch-terminal" = {
        name = "Launch terminal";
        keys = [ "Meta+Q" "Meta+T" ];
        command = "kitty";
      };
      "launch-browser" = {
        name = "Launch browser";
        key = "Meta+W";
        command = "zen-beta";
      };
    };
    # Dolphin already sits on Meta+E

    shortcuts.plasmashell = {
      "manage activities" = "none";
      # Does nothing with the Aero start menu; a Super tap opens it via its
      # own shortcut (./theme.nix)
      "activate application launcher" = "none";
    } # Meta+1..9 are desktops, not taskbar entries
    // builtins.listToAttrs (map (n: {
      name = "activate task manager entry ${toString n}";
      value = "none";
    }) (builtins.genList (i: i + 1) 9));

    shortcuts.kwin = {
      "Window Close" = [ "Meta+C" "Alt+F4" ];
      "Window Maximize" = [ "Meta+X" "Meta+M" "Meta+Shift+F" ]; # toggles
      "Window Minimize" = "Meta+Z";
      "Window Fullscreen" = "Meta+F";
      "Overview" = "Meta+O";

      # focus-column / focus-window
      "Switch Window Left" = "Meta+Left";
      "Switch Window Right" = "Meta+Right";
      "Switch Window Up" = "Meta+Up";
      "Switch Window Down" = [ "Meta+Down" "Meta+J" ];

      # move-column / move-window
      "Window Quick Tile Left" = [ "Meta+Ctrl+Left" "Meta+Ctrl+H" ];
      "Window Quick Tile Right" = [ "Meta+Ctrl+Right" "Meta+Ctrl+L" ];
      "Window Quick Tile Top" = [ "Meta+Ctrl+Up" "Meta+Ctrl+K" ];
      "Window Quick Tile Bottom" = [ "Meta+Ctrl+Down" "Meta+Ctrl+J" ];

      # focus-monitor / move-column-to-monitor
      "Switch to Screen to the Left" = [ "Meta+Shift+Left" "Meta+Shift+H" ];
      "Switch to Screen to the Right" = [ "Meta+Shift+Right" "Meta+Shift+L" ];
      "Switch to Screen Above" = [ "Meta+Shift+Up" "Meta+Shift+K" ];
      "Switch to Screen Below" = [ "Meta+Shift+Down" "Meta+Shift+J" ];
      "Window One Screen to the Left" = [ "Meta+Shift+Ctrl+Left" "Meta+Shift+Ctrl+H" ];
      "Window One Screen to the Right" = [ "Meta+Shift+Ctrl+Right" "Meta+Shift+Ctrl+L" ];
      "Window One Screen Up" = [ "Meta+Shift+Ctrl+Up" "Meta+Shift+Ctrl+K" ];
      "Window One Screen Down" = [ "Meta+Shift+Ctrl+Down" "Meta+Shift+Ctrl+J" ];

      # focus-workspace-down/up, move-column-to-workspace-down/up
      "Switch to Next Desktop" = [ "Meta+PgDown" "Meta+U" ];
      "Switch to Previous Desktop" = [ "Meta+PgUp" "Meta+I" ];
      "Window to Next Desktop" = [ "Meta+Ctrl+PgDown" "Meta+Ctrl+U" ];
      "Window to Previous Desktop" = [ "Meta+Ctrl+PgUp" "Meta+Ctrl+I" ];

      # KDE defaults that sat on the keys above
      "Window to Next Screen" = "none";
      "Window to Previous Screen" = "none";
      "Switch One Desktop to the Left" = "none";
      "Switch One Desktop to the Right" = "none";
      "Switch One Desktop Up" = "none";
      "Switch One Desktop Down" = "none";
      "Window One Desktop to the Left" = "none";
      "Window One Desktop to the Right" = "none";
      "Window One Desktop Up" = "none";
      "Window One Desktop Down" = "none";
    }
    # focus-workspace N, move-column-to-workspace N, move-window-to-workspace N
    // builtins.listToAttrs (builtins.concatMap (n: let k = toString n; in [
      { name = "Switch to Desktop ${k}"; value = "Meta+${k}"; }
      { name = "Window to Desktop ${k}"; value = [ "Meta+Ctrl+${k}" "Meta+Shift+${k}" ]; }
    ]) (builtins.genList (i: i + 1) 9));

    shortcuts.ksmserver = {
      "Lock Session" = [ "Meta+L" "Meta+Alt+L" "Screensaver" ];
      "Log Out" = [ "Ctrl+Alt+Del" "Meta+Shift+E" ];
    };
    shortcuts.org_kde_powerdevil."Turn Off Screen" = "Meta+Shift+P";

    shortcuts."services/org.kde.krunner.desktop"._launch =
      [ "Alt+Space" "Alt+F2" "Search" ];

    # Print = region, Ctrl+Print = screen, Alt+Print = window (like niri)
    spectacle.shortcuts = {
      captureRectangularRegion = [ "Print" "Meta+Shift+S" ];
      captureCurrentMonitor = "Ctrl+Print";
      captureActiveWindow = "Alt+Print";
      launch = "none";
    };

    # No Baloo file indexer (memory + disk churn); Dolphin/KRunner still
    # search by filename, just not file contents
    configFile.baloofilerc."Basic Settings"."Indexing-Enabled" = false;

    # Added this back from ente auth
    configFile.kwalletrc = {
      Wallet.Enabled = true;
      "org.freedesktop.secrets".apiEnabled = true;
    };

    # Keyboard layouts: US + Lithuanian, toggle with Meta+Space
    input.keyboard = {
      layouts = [
        { layout = "us"; }
        { layout = "lt"; }
      ];
      options = [ "grp:win_space_toggle" ];
    };

    # Invert scrolling on touchpad
    input.touchpads = [
      {
        enable = true;
        naturalScroll = true;
        name = "MSFT0001:01 06CB:CE78 Touchpad";
        vendorId = "06cb";
        productId = "ce78";
      }
    ];

    # No panels here: the Aero session builds its own Win7 taskbar (start
    # orb, task bar, tray, clock, show-desktop) on first login, and
    # plasma-manager's panel script would replace it with a plain one.
  };

  # The repo's wallpapers, listed in Plasma's wallpaper picker
  xdg.dataFile."wallpapers/wither" = {
    source = ../../wallpapers;
    recursive = true; # a real folder, so the picker scans into it
  };
}
