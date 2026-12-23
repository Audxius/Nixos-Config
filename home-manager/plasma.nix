{ inputs, lib, config, pkgs, ... }: {
  imports = [
    inputs.plasma-manager.homeModules.plasma-manager
  ];

  programs.plasma = {

    enable = true;

    # Makes it open an empty session on reboot
    session.sessionRestore = {
      restoreOpenApplicationsOnLogin = "startWithEmptySession";
    };

    # Fixes natural scroll
    input.touchpads = [
      {
        name = "MSFT0001:01 06CB:CE78 Touchpad";
        vendorId = "06cb";
        productId = "ce78";
        naturalScroll = true;
      }
    ];

    # Enables numlock on startup
    configFile."kcminputrc"."Keyboard"."NumLock" = 0;

    workspace.lookAndFeel = "org.kde.breezedark.desktop";
    workspace.wallpaper = "/etc/nixos/wallpaper/purple-nix.png";
    kscreenlocker = {
      autoLock = true;
      timeout = 10; # Minutes
      lockOnResume = true;
      passwordRequired = true;

      appearance = {
        wallpaper = /etc/nixos/wallpaper/purple-nix.png;
        alwaysShowClock = true;
        showMediaControls = false;
        };
    };
    
    hotkeys.commands = {
        "launch-kitty"   = { name = "Kitty";   key = "Meta+Q"; command = "kitty -e zellij"; };
        "launch-dolphin" = { name = "Dolphin"; key = "Meta+E"; command = "dolphin"; };
        "launch-zen"     = { name = "Zen";     key = "Meta+B"; command = "zen"; };
    };

    shortcuts.kwin = {
        "Window Close"    = "Meta+C";
        "Window Maximize" = "Meta+X";
        "Window Minimize" = "Meta+Z";
        "Window Fullscreen" = "Meta+F";
    };

    shortcuts.plasmashell = {
        "manage activities" = "none";
    };

    panels = [{

        widgets = [

        { kickoff.icon = "nix-snowflake-white"; }

        "org.kde.plasma.pager"
        "org.kde.plasma.icontasks"
        "org.kde.plasma.marginsseparator"

        {
            systemTray.items = {
                shown = [
                    "org.kde.plasma.volume"               # Audio
                    "org.kde.plasma.keyboardlayout"       # Keyboard layout
                    "org.kde.plasma.networkmanagement"    # Networks
                    "org.kde.plasma.clipboard"            # Clipboard
                ];
                
                hidden = [
                    "org.kde.plasma.katesessions"         # Kate sessions
                    "org.kde.plasma.brightness"           # Brightness
                    "org.kde.kscreen"                     # Display configuration
                    "org.kde.plasma.dwellclicker"         # Dwell clicker
                    "org.kde.plasma.keyboardindicator"    # Lock key status
                    "org.kde.merkuro.contact.applet"      # Contacts
                    "org.kde.plasma.diskquota"            # Disk quota
                    "org.kde.plasma.manage-inputmethod"   # Input method
                    "org.kde.plasma.mediacontroller"      # Media player
                    "org.kde.plasma.trash"                # Trashcan
                    "org.kde.plasma.weather"              # Weather
                ];
            };
        }
        {
            digitalClock.calendar.firstDayOfWeek = "monday";
            digitalClock.date.format = "isoDate";
            digitalClock.time.format = "12h";
        }

        "org.kde.plasma.showdesktop"

      ];
    }];
  };

}
