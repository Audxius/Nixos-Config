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

    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      # theme = "oxygen";
      # No wallpaper here: pick it in Plasma. Setting it here re-applied it
      # on every rebuild; ../../wallpapers is in the picker instead (below).
    };
    # Launch terminal
    shortcuts.plasmashell."manage activities" = "none";
    hotkeys.commands."launch-terminal" = {
      name = "Launch terminal";
      key = "Meta+Q";
      command = "kitty";
    };

    # Shorctuts for the top right bar functionality
    shortcuts.kwin = {
      "Window Close" = [ "Meta+C" "Alt+F4" ];
      "Window Maximize" = "Meta+X";   # toggles: maximize <-> restore
      "Window Minimize" = "Meta+Z";
    };

    # No Baloo file indexer (memory + disk churn); Dolphin/KRunner still
    # search by filename, just not file contents
    configFile.baloofilerc."Basic Settings"."Indexing-Enabled" = false;

    # Default terminal is kitty (konsole isn't installed): used by "Run in
    # terminal" .desktop files, Dolphin's "Open Terminal" and so on
    configFile.kdeglobals.General = {
      TerminalApplication = "kitty";
      TerminalService = "kitty.desktop";
    };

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

    # Taskbar configuration
    panels = [
      {
        location = "bottom";
        height = 44;
        floating = false;
        hiding = "none";
        widgets = [
          {
            kickoff = {
              icon = "nix-snowflake-white";
            };
          }
          {
            iconTasks = {
              launchers = [
                "applications:org.kde.dolphin.desktop"
                "applications:discord.desktop"
                "applications:zen-beta.desktop"
              ];
            };
          }
          "org.kde.plasma.marginsseparator"
          {
            systemTray.items = {
              shown = [
                "org.kde.plasma.clipboard"
                "org.kde.plasma.volume"
                "org.kde.plasma.brightness"
                "org.kde.plasma.keyboardlayout"
                "org.kde.plasma.networkmanagement"
              ];
              configs.battery.showPercentage = true;
            };
          }
          {
            digitalClock = {
              time.format = "12h";
              date = {
                enable = true;
                format = "isoDate"; # → 2026-07-05
                position = "belowTime";
              };
              calendar.firstDayOfWeek = "monday";
            };
          }
          "org.kde.plasma.showdesktop"
        ];
      }
    ];
  };

  # The repo's wallpapers, listed in Plasma's wallpaper picker
  xdg.dataFile."wallpapers/wither" = {
    source = ../../wallpapers;
    recursive = true;
  };
}
