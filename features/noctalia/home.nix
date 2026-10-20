# features/noctalia/home.nix — home-manager side of the Noctalia feature.
#
# Imported only when `noctalia = true` in features.nix.
{ lib, pkgs, ... }:

let
  # Drop the "Bluetooth enabled/disabled" toasts: the USB BT chip resets on every
  # suspend/resume, so they fire on each wake without anything being toggled.
  noctalia-shell = pkgs.noctalia-shell.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace Services/Networking/BluetoothService.qml \
        --replace-warn 'ToastService.showNotice(I18n.tr("common.bluetooth"), I18n.tr("common.enabled"), "bluetooth");' "" \
        --replace-warn 'ToastService.showNotice(I18n.tr("common.bluetooth"), I18n.tr("common.disabled"), "bluetooth-off");' ""
    '';
  });

  noctalia = "${noctalia-shell}/bin/noctalia-shell";

  # `ipc "launcher toggle"` -> spawn "<noctalia>" "ipc" "call" "launcher" "toggle";
  ipc = cmd:
    "spawn ${
      lib.concatMapStringsSep " " (a: ''"${a}"'')
      ([ noctalia "ipc" "call" ] ++ lib.splitString " " cmd)
    };";
in
{
  home.packages = [ noctalia-shell ];

  # Started by niri only, so it doesn't also launch in the Plasma / Hyprland sessions.
  systemd.user.services.noctalia = {
    Unit = {
      Description = "Noctalia desktop shell";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = noctalia;
      Restart = "on-failure";
    };
    Install.WantedBy = [ "niri.service" ];
  };

  # Shell settings (bar, widgets, wallpaper, idle, ...) from ./settings.nix.
  # Read-only symlink: edit settings.nix and rebuild, GUI changes won't persist.
  xdg.configFile."noctalia/settings.json".text = builtins.toJSON (import ./settings.nix);

  # Keybinds. Included from niri's config.kdl; binds in an include override
  # conflicting stock ones (Super+Alt+L swaylock, wpctl/brightnessctl keys).
  xdg.configFile."niri/noctalia.kdl".text = ''
    binds {
        XF86Launch7         hotkey-overlay-title="Open Launcher (tap Super)" { ${ipc "launcher toggle"} }
        Mod+S               hotkey-overlay-title="Control Center" { ${ipc "controlCenter toggle"} }
        Mod+K               hotkey-overlay-title="Power Menu" { ${ipc "sessionMenu toggle"} }
        Mod+H               hotkey-overlay-title="Noctalia Settings" { ${ipc "settings toggle"} }
        Mod+Shift+Comma     hotkey-overlay-title=null { ${ipc "settings toggle"} }
        Mod+L               hotkey-overlay-title="Lock the Screen" { ${ipc "lockScreen lock"} }
        // Fn+F7 (display switch) sends Super+P on this laptop.
        Mod+P               hotkey-overlay-title="Mirror Displays" { ${ipc "plugin:mirror-mirror toggle"} }
        Super+Alt+L         hotkey-overlay-title=null { ${ipc "lockScreen lock"} }

        XF86AudioRaiseVolume  allow-when-locked=true { ${ipc "volume increase"} }
        XF86AudioLowerVolume  allow-when-locked=true { ${ipc "volume decrease"} }
        XF86AudioMute         allow-when-locked=true { ${ipc "volume muteOutput"} }
        XF86MonBrightnessUp   allow-when-locked=true { ${ipc "brightness increase"} }
        XF86MonBrightnessDown allow-when-locked=true { ${ipc "brightness decrease"} }
    }
  '';

  xdg.configFile."niri/config.kdl".text = lib.mkAfter ''

    // Added by noctalia/home.nix
    include "noctalia.kdl"
  '';
}
