{ osConfig, inputs, pkgs, ... }:

# The look: Windows 7 Aero / Frutiger Aero, via AeroThemePlasma
# (system side in system/aero.nix, which installs everything used here).
#
#   Plasma style   Seven-Black (glass taskbar, start menu, popups)
#   App style      Kvantum + Windows7Aero (dark mode: Breeze)
#   Colors         Aero (dark mode: Aero Dark, ./aero-dark)
#   Window deco    SMOD (Win7 glass frames and buttons)
#   Icons          Windows 7 Aero
#   Cursor         aero-drop
#   Fonts          Segoe UI 9 + JetBrainsMono Nerd Font
#   Effects        Aero glass blur, Aero Peek/Snap/Glow, Win7 animations
#
# The first five come with the global theme, which Plasma's light/dark
# switch flips; the rest is set here. GTK apps get the matching bits in
# ./gtk.nix.

let
  atp = inputs.aerothemeplasma-nix.packages.${pkgs.stdenv.hostPlatform.system};

  # The overrides below go in ~/.local/share, which Plasma (and the lock
  # screen) prefer over the system copies.

  # ATP's battery widget, but when it sits on the panel it shows a
  # tray-sized icon plus the percentage as text (./patches/battery-label.qml)
  # and its popup looks like the tray's flyouts (./patches/battery-popup.qml)
  battery = pkgs.runCommand "aerothemeplasma-battery-label" {
    nativeBuildInputs = [ pkgs.perl ];
    patch = ./patches/battery-label.qml;
    popupPatch = ./patches/battery-popup.qml;
  } ''
    cp -r ${atp.battery}/share/plasma/plasmoids/io.gitgud.wackyideas.battery $out
    chmod -R u+w $out
    perl -0pi -e '
      BEGIN { local $/; open my $h, "<", $ENV{patch} or die; $patch = <$h>; }
      s/^    property alias model: view\.model\n/$patch/m or die "battery: model anchor moved";
      s/^(import org\.kde\.kirigami as Kirigami\n)/$1import org.kde.plasma.components as PlasmaComponents3\n/m
        or die "battery: import anchor moved";
      s/^(        visible: root\.isConstrained && !powerModeIcon\.visible && root\.hasInternalBatteries)$/$1 && !root.witherLabel/m
        or die "battery: icon anchor moved";
    ' $out/contents/ui/CompactRepresentation.qml
    perl -0pi -e '
      BEGIN { local $/; open my $h, "<", $ENV{popupPatch} or die; $patch = <$h>; }
      s/^        readonly property int flyoutImplicitHeight: dialogItem\.contentItem\.implicitHeight\n/$patch/m
        or die "battery: popup anchor moved";
    ' $out/contents/ui/main.qml
  '';

  # ATP's system tray with a bigger clipboard popup and a "Clear All
  # Notifications" link in the notifications popup (./patches/systray.pl)
  systray = pkgs.runCommand "aerothemeplasma-systemtray-tweaks" {
    nativeBuildInputs = [ pkgs.perl ];
  } ''
    cp -r ${atp.systemtray}/share/plasma/plasmoids/io.gitgud.wackyideas.systemtray $out
    chmod -R u+w $out
    perl -0pi ${./patches/systray.pl} $out/contents/ui/ExpandedRepresentation.qml
  '';

  # Aero Dark global theme: ATP's "Windows 7 style" with dark app colours
  # (./aero-dark/AeroDark.colors, Breeze Dark with Aero's blue) and Breeze
  # widgets, as the Kvantum theme only comes in light. Everything else
  # (splash, logout screen, sounds) is shared with the light one.
  aeroDark = pkgs.runCommand "aero-dark-lookandfeel" { } ''
    mkdir -p $out/contents
    for f in ${atp.authui7}/share/plasma/look-and-feel/authui7/contents/*; do
      [ "$(basename $f)" = defaults ] || ln -s $f $out/contents/
    done
    cp ${./aero-dark/defaults} $out/contents/defaults
    cp ${./aero-dark/metadata.json} $out/metadata.json
  '';

  # Lock screen banner: "NixOS <release>" in place of "Windows 7 Ultimate"
  branding = pkgs.runCommand "aero-nixos-branding.png" {
    nativeBuildInputs = [ pkgs.imagemagick pkgs.librsvg ];
  } ''
    export HOME=$TMPDIR
    bash ${./branding/make-branding.sh} \
      ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg \
      "$(find ${atp.segoe-ui}/share/fonts -name '*-SegoeUI.ttf' | head -n1)" \
      ${osConfig.system.nixos.release} $out
  '';

  # ATP's shell package (taskbar, desktop, lock screen) with that banner
  shell = pkgs.runCommand "aerothemeplasma-shell-nixos" { } ''
    cp -r ${atp.shell}/share/plasma/shells/io.gitgud.wackyideas.desktop $out
    chmod -R u+w $out
    cp ${branding} $out/contents/images/branding.png
  '';
in
{
  xdg.dataFile."plasma/plasmoids/io.gitgud.wackyideas.battery".source = battery;
  xdg.dataFile."plasma/plasmoids/io.gitgud.wackyideas.systemtray".source = systray;
  xdg.dataFile."plasma/shells/io.gitgud.wackyideas.desktop".source = shell;
  xdg.dataFile."plasma/look-and-feel/wither.aero.dark".source = aeroDark;
  xdg.dataFile."color-schemes/AeroDark.colors".source = ./aero-dark/AeroDark.colors;

  # Account picture (start menu, lock screen): "Gerbera Daisy Flower" by
  # Jonathan Zander (Digon3), CC BY-SA 3.0, Wikimedia Commons
  home.file.".face.icon".source = ./branding/user.jpg;

  # Fonts apps fall back to (GTK, browsers, Electron)
  fonts.fontconfig = {
    enable = true;
    subpixelRendering = "rgb"; # ClearType-style
    defaultFonts = {
      sansSerif = [ "Segoe UI" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
    };
  };

  # Same cursor everywhere (Plasma, GTK, XWayland, niri)
  home.pointerCursor = {
    enable = true;
    name = "aero-drop";
    package = atp.cursors;
    size = 32;
    gtk.enable = true;
    x11.enable = true;
  };

  programs.plasma = {
    # The theme pieces (Plasma style, colours, icons, cursor, widget style,
    # window frames, splash) come from the global theme, not set one by one
    # here: Plasma's light/dark switch swaps the whole global theme, and
    # pinned pieces would fight it. Light = ATP's "Windows 7 style"
    # (authui7), dark = Aero Dark (./aero-dark): the same glass, dark apps.
    startup.startupScript.aero-global-theme = {
      runAlways = true;
      text = ''
        # Plasma deletes the key when the stock Breeze theme is picked; that
        # (or plain Breeze/Breeze Dark) means Aero was never applied or the
        # switch fell back to Breeze, so put Aero back
        current=$(${pkgs.kdePackages.kconfig}/bin/kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage)
        case "$current" in
          "" | org.kde.breeze.desktop | org.kde.breezedark.desktop)
            ${pkgs.kdePackages.plasma-workspace}/bin/plasma-apply-lookandfeel --apply authui7 ;;
        esac
      '';
    };

    fonts = {
      general = { family = "Segoe UI"; pointSize = 9; };
      menu = { family = "Segoe UI"; pointSize = 9; };
      toolbar = { family = "Segoe UI"; pointSize = 9; };
      small = { family = "Segoe UI"; pointSize = 8; };
      windowTitle = { family = "Segoe UI"; pointSize = 9; };
      fixedWidth = { family = "JetBrainsMono Nerd Font"; pointSize = 10; };
    };

    # Taskbar tweaks on top of ATP's default layout: Nix logo on the start
    # orb (drawn by ./orb/make-orb.sh), a Super tap opening the start menu,
    # and the battery moved out of the tray to sit before the clock with its
    # percentage (the tray only has room for bare icons).
    #
    # The start menu isn't a regular Plasma launcher, so Plasma's own
    # "activate application launcher" (what Super normally calls) can't open
    # it; it gets its own shortcut ("activate widget <id>"). With keyd on
    # (features/niri) a Super tap reaches Plasma as XF86Launch7, so that's
    # the shortcut and KWin's own Super-tap action is switched off (it would
    # toggle the menu a second time). Without keyd, KWin's Super tap calls
    # the shortcut directly.
    startup.desktopScript.aero-taskbar = {
      runAlways = true;
      text = ''
        panels().forEach(function (panel) {
          panel.widgets("io.gitgud.wackyideas.SevenStart").forEach(function (w) {
            w.currentConfigGroup = ["General"];
            w.writeConfig("customButtonImage", "file://${./orb/nix-orb.png}");
            w.globalShortcut = "Launch (7)";
          });

          var trays = panel.widgets("io.gitgud.wackyideas.systemtray");
          if (trays.length == 0) return;
          var tray = trays[0];
          tray.currentConfigGroup = ["General"];
          tray.writeConfig("extraItems", tray.readConfig("extraItems", []).filter(function (i) {
            return i != "io.gitgud.wackyideas.battery";
          }));
          tray.writeConfig("shownItems", []);

          var bats = panel.widgets("io.gitgud.wackyideas.battery");
          var bat = bats.length ? bats[0] : panel.addWidget("io.gitgud.wackyideas.battery");
          bat.currentConfigGroup = ["General"];
          bat.writeConfig("showPercentage", true);
        });
      '';
      postCommands = let
        kwriteconfig = "${pkgs.kdePackages.kconfig}/bin/kwriteconfig6";
        kreadconfig = "${pkgs.kdePackages.kconfig}/bin/kreadconfig6";
        appletsrc = "plasma-io.gitgud.wackyideas.desktop-appletsrc";
        eval = js: "qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '${js}'";
      in ''
        start_id=$(${eval ''panels().forEach(function (p) { p.widgets("io.gitgud.wackyideas.SevenStart").forEach(function (w) { print(w.id); }); });''} | head -n1)
        if systemctl is-active --quiet keyd; then
          ${kwriteconfig} --file kwinrc --group ModifierOnlyShortcuts --key Meta ""
        elif [ -n "$start_id" ]; then
          ${kwriteconfig} --file kwinrc --group ModifierOnlyShortcuts --key Meta \
            "org.kde.kglobalaccel,/component/plasmashell,org.kde.kglobalaccel.Component,invokeShortcut,activate widget $start_id"
        fi
        qdbus org.kde.KWin /KWin reconfigure

        # Widgets can't be reordered from the desktop script and a new one
        # lands at the end, so the battery is put right after the tray in
        # the saved layout; the shell picks that up when it restarts (once).
        ${eval ''
          panels().forEach(function (p) {
            var tray = p.widgets("io.gitgud.wackyideas.systemtray")[0];
            var bat = p.widgets("io.gitgud.wackyideas.battery")[0];
            if (!tray || !bat) return;
            var order = [];
            p.widgets().forEach(function (w) {
              if (w.id == bat.id) return;
              order.push(w.id);
              if (w.id == tray.id) order.push(bat.id);
            });
            print(p.id + " " + order.join(";") + "\n");
          });
        ''} | while read -r panel_id want; do
          [ -n "$want" ] || continue
          have=$(${kreadconfig} --file ${appletsrc} --group Containments --group "$panel_id" --group General --key AppletOrder)
          if [ "$have" != "$want" ]; then
            ${kwriteconfig} --file ${appletsrc} --group Containments --group "$panel_id" --group General \
              --key AppletOrder "$want"
            touch "$XDG_RUNTIME_DIR/aero-taskbar-restart"
          fi
        done
        if [ -e "$XDG_RUNTIME_DIR/aero-taskbar-restart" ]; then
          rm "$XDG_RUNTIME_DIR/aero-taskbar-restart"
          systemctl --user restart plasma-aeroshell.service
        fi
      '';
    };

    # Win7 layout: app icon (window menu) left, min/max/close right
    kwin.titlebarButtons = {
      left = [ "more-window-actions" ];
      right = [ "minimize" "maximize" "close" ];
    };

    configFile = {
      kdeglobals.General = {
        XftAntialias = true;
        XftSubPixel = "rgb";
        XftHintStyle = "hintslight";
      };

      "Kvantum/kvantum.kvconfig".General.theme = "Windows7Aero";

      # KDE's GTK-sync service rewrites the GTK settings from the (light)
      # Aero colours at every login, flipping Zen/Discord/GTK apps back to
      # light. GTK is handled by ./gtk.nix instead.
      kded5rc."Module-gtkconfig".autoload = false;

      # What Plasma's light/dark switch flips between (stock: Breeze)
      kdeglobals.KDE = {
        DefaultLightLookAndFeel = "authui7";
        DefaultDarkLookAndFeel = "wither.aero.dark";
      };
      # Global themes only name the cursor; keep Win7's size
      kcminputrc.Mouse.cursorSize = 32;

      kwinrc = {
        "org.kde.kdecoration2" = {
          BorderSize = "Normal";
          BorderSizeAuto = true;
        };
        # Alt+Tab with live thumbnails, like Win7
        TabBox.LayoutName = "thumbnail_aero";

        # Aero glass. The colour/tint is picked in its settings, not here.
        Effect-aeroglassblur = {
          # Stays glass when maximized: the "opaque when maximized" mode
          # just paints the bars a flat slab of the tint colour
          MaximizeColorization = false;
          # Frostier than the default 3, so what's behind glass (and behind
          # kitty) is a soft blur instead of readable shapes
          BlurStrength = 7;
          # kitty's see-through background gets the same blur, without the
          # tint colour washing over the text
          WindowClasses = "kitty";
          ExcludedColorization = "kitty";
        };

        # ATP's effects replace KWin's own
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
          aeroshell-thumbnailsEnabled = true;
          minimizeallEnabled = true;

          blurEnabled = false;
          contrastEnabled = false;
          loginEnabled = false;
          logoutEnabled = false;
          maximizeEnabled = false;
          scaleEnabled = false;
          squashEnabled = false;
          slideEnabled = false;
          fadeEnabled = false;
          slidingpopupsEnabled = false;
          slidingnotificationsEnabled = false;
          dialogparentEnabled = false;
          fadingpopupsEnabled = false;
          windowapertureEnabled = false;
          magiclampEnabled = false;
          wobblywindowsEnabled = false;
          translucencyEnabled = false;
        };
      };
    };
  };
}
