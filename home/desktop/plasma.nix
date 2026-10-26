{ inputs, pkgs, ... }:

let
  font = family: pointSize: { inherit family pointSize; };
  # 1..9, for the desktop shortcuts
  nums = builtins.genList (i: toString (i + 1)) 9;
in
{
  imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

  programs.plasma = {
    enable = true;

    # ---- Look: Windows 7 Aero (packages from system/aero.nix) ----
    workspace = {
      theme = "Seven-Black";            # glass panel + popups
      colorScheme = "AeroDark";         # ./AeroDark.colors: Breeze Dark with Aero blue
      iconTheme = "Windows 7 Aero";
      cursor = { theme = "aero-drop"; size = 32; };
      soundTheme = "Windows 7";
      windowDecorations = { library = "org.smod.smod"; theme = "SMOD"; };
    };

    fonts = {
      general = font "Segoe UI" 9;
      menu = font "Segoe UI" 9;
      toolbar = font "Segoe UI" 9;
      small = font "Segoe UI" 8;
      windowTitle = font "Segoe UI" 9;
      fixedWidth = font "JetBrainsMono Nerd Font" 10;
    };

    kwin.titlebarButtons = {
      left = [ "more-window-actions" ];
      right = [ "minimize" "maximize" "close" ];
    };

    kscreenlocker.appearance.wallpaper = ../../wallpapers/city.jpg;

    configFile = {
      kdeglobals.General = {
        XftAntialias = true;
        XftSubPixel = "rgb";
        XftHintStyle = "hintslight";
      };

      kwinrc = {
        TabBox.LayoutName = "thumbnail_aero";   # Win7 Alt+Tab
        # Super tap opens the launcher (the old Aero setup had cleared it)
        ModifierOnlyShortcuts.Meta = "org.kde.plasmashell,/PlasmaShell,org.kde.PlasmaShell,activateLauncherMenu";

        Effect-aeroglassblur = {
          MaximizeColorization = false;
          BlurStrength = 7;
          WindowClasses = "kitty";        # blur behind kitty, without the tint
          ExcludedColorization = "kitty";
        };

        # Aero effects on, the stock ones they replace off
        Plugins = {
          aeroglassblurEnabled = true;
          aeroglideEnabled = true;
          smodglowEnabled = true;
          smodpeekeffectEnabled = true;
          smodpeekscriptEnabled = true;
          libkwin_effect_smodsnapEnabled = true;
          launchfeedbackEnabled = true;
          fadingpopupsaeroEnabled = true;
          squashaeroEnabled = true;
          dimscreenaeroEnabled = true;

          blurEnabled = false;
          contrastEnabled = false;
          maximizeEnabled = false;
          scaleEnabled = false;
          squashEnabled = false;
          fadeEnabled = false;
          fadingpopupsEnabled = false;
          slidingpopupsEnabled = false;
          dimscreenEnabled = false;
          # and stock ones Win7 doesn't have
          slideEnabled = false;
          loginEnabled = false;
          logoutEnabled = false;
          dialogparentEnabled = false;
          windowapertureEnabled = false;
          slidingnotificationsEnabled = false;
          translucencyEnabled = false;
        };
      };

      # No Baloo content indexing (filenames are still searchable)
      baloofilerc."Basic Settings"."Indexing-Enabled" = false;

      # KWallet as the secret service (Ente Auth needs it)
      kwalletrc = {
        Wallet.Enabled = true;
        "org.freedesktop.secrets".apiEnabled = true;
      };
    };

    # ---- Behaviour ----
    session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

    input.keyboard = {
      numlockOnStartup = "on";
      layouts = [ { layout = "us"; } { layout = "lt"; } ];
      options = [ "grp:win_space_toggle" ];   # Meta+Space switches layout
    };

    input.touchpads = [{
      enable = true;
      naturalScroll = true;
      name = "MSFT0001:01 06CB:CE78 Touchpad";
      vendorId = "06cb";
      productId = "ce78";
    }];

    kwin.virtualDesktops = { number = 5; rows = 1; };

    # ---- Shortcuts: same keys as niri (features/niri/config.kdl) ----
    hotkeys.commands = {
      launch-terminal = { name = "Launch terminal"; keys = [ "Meta+Q" "Meta+T" ]; command = "kitty"; };
      launch-browser = { name = "Launch browser"; key = "Meta+W"; command = "zen-beta"; };
    };

    shortcuts.plasmashell = {
      "manage activities" = "none";
    } # Meta+1..9 are desktops, not taskbar entries
    // builtins.listToAttrs (map (n: { name = "activate task manager entry ${n}"; value = "none"; }) nums);

    shortcuts.kwin = {
      "Window Close" = [ "Meta+C" "Alt+F4" ];
      "Window Maximize" = [ "Meta+X" "Meta+M" "Meta+Shift+F" ];
      "Window Minimize" = "Meta+Z";
      "Window Fullscreen" = "Meta+F";
      "Overview" = "Meta+O";

      "Switch Window Left" = "Meta+Left";
      "Switch Window Right" = "Meta+Right";
      "Switch Window Up" = "Meta+Up";
      "Switch Window Down" = [ "Meta+Down" "Meta+J" ];

      "Window Quick Tile Left" = [ "Meta+Ctrl+Left" "Meta+Ctrl+H" ];
      "Window Quick Tile Right" = [ "Meta+Ctrl+Right" "Meta+Ctrl+L" ];
      "Window Quick Tile Top" = [ "Meta+Ctrl+Up" "Meta+Ctrl+K" ];
      "Window Quick Tile Bottom" = [ "Meta+Ctrl+Down" "Meta+Ctrl+J" ];

      "Switch to Screen to the Left" = [ "Meta+Shift+Left" "Meta+Shift+H" ];
      "Switch to Screen to the Right" = [ "Meta+Shift+Right" "Meta+Shift+L" ];
      "Switch to Screen Above" = [ "Meta+Shift+Up" "Meta+Shift+K" ];
      "Switch to Screen Below" = [ "Meta+Shift+Down" "Meta+Shift+J" ];
      "Window One Screen to the Left" = [ "Meta+Shift+Ctrl+Left" "Meta+Shift+Ctrl+H" ];
      "Window One Screen to the Right" = [ "Meta+Shift+Ctrl+Right" "Meta+Shift+Ctrl+L" ];
      "Window One Screen Up" = [ "Meta+Shift+Ctrl+Up" "Meta+Shift+Ctrl+K" ];
      "Window One Screen Down" = [ "Meta+Shift+Ctrl+Down" "Meta+Shift+Ctrl+J" ];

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
    // builtins.listToAttrs (builtins.concatMap (n: [
      { name = "Switch to Desktop ${n}"; value = "Meta+${n}"; }
      { name = "Window to Desktop ${n}"; value = [ "Meta+Ctrl+${n}" "Meta+Shift+${n}" ]; }
    ]) nums);

    shortcuts.ksmserver = {
      "Lock Session" = [ "Meta+L" "Meta+Alt+L" "Screensaver" ];
      "Log Out" = [ "Ctrl+Alt+Del" "Meta+Shift+E" ];
    };
    shortcuts.org_kde_powerdevil."Turn Off Screen" = "Meta+Shift+P";
    shortcuts."services/org.kde.krunner.desktop"._launch = [ "Alt+Space" "Alt+F2" "Search" ];

    spectacle.shortcuts = {
      captureRectangularRegion = [ "Print" "Meta+Shift+S" ];
      captureCurrentMonitor = "Ctrl+Print";
      captureActiveWindow = "Alt+Print";
      launch = "none";
    };
  };

  xdg.dataFile."color-schemes/AeroDark.colors".source = ./AeroDark.colors;
  # The repo's wallpapers, in Plasma's wallpaper picker
  xdg.dataFile."wallpapers/wither" = { source = ../../wallpapers; recursive = true; };
  # Account picture: "Gerbera Daisy Flower" by Jonathan Zander, CC BY-SA 3.0
  home.file.".face.icon".source = ./user.jpg;

  # Same cursor in GTK, XWayland and niri
  home.pointerCursor = {
    name = "aero-drop";
    package = inputs.aerothemeplasma-nix.packages.${pkgs.stdenv.hostPlatform.system}.cursors;
    size = 32;
    gtk.enable = true;
    x11.enable = true;
  };

  fonts.fontconfig = {
    enable = true;
    subpixelRendering = "rgb";
    defaultFonts = {
      sansSerif = [ "Segoe UI" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };
}
