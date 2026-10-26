# features/noctalia/home.nix — home-manager side of the Noctalia feature.
#
# Imported only when `noctalia = true` in features.nix.
{ lib, pkgs, ... }:

let
  noctalia = lib.getExe pkgs.noctalia;

  # `msg "panel-toggle launcher"` -> spawn "<noctalia>" "msg" "panel-toggle" "launcher";
  msg = cmd:
    "spawn ${
      lib.concatMapStringsSep " " (a: ''"${a}"'')
      ([ noctalia "msg" ] ++ lib.splitString " " cmd)
    };";

  # Checked at build time, so a typo or a key renamed upstream fails the
  # rebuild instead of showing up as a warning in the running shell.
  rawConfig = (pkgs.formats.toml { }).generate "config.toml" (import ./settings.nix { inherit pkgs; });
  config = pkgs.runCommand "noctalia-config.toml" { } ''
    ${noctalia} config validate ${rawConfig}
    cp ${rawConfig} $out
  '';
in
{
  home.packages = [ pkgs.noctalia ];

  # Started by niri only, so it doesn't also launch in Plasma.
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
  # Hot-reloaded on change. GUI changes go to ~/.local/state/noctalia/settings.toml.
  xdg.configFile."noctalia/config.toml".source = config;

  # Keybinds. Included from niri's config.kdl; binds in an include override
  # conflicting stock ones (Super+Alt+L swaylock, wpctl/brightnessctl keys).
  xdg.configFile."niri/noctalia.kdl".text = ''
    binds {
        XF86Launch7         hotkey-overlay-title="Open Launcher (tap Super)" { ${msg "panel-toggle launcher"} }
        Mod+D               hotkey-overlay-title=null { ${msg "panel-toggle launcher"} }
        Mod+S               hotkey-overlay-title="Control Center" { ${msg "panel-toggle control-center"} }
        Mod+K               hotkey-overlay-title="Power Menu" { ${msg "panel-toggle session"} }
        Mod+H               hotkey-overlay-title="Noctalia Settings" { ${msg "settings-toggle"} }
        Mod+Shift+Comma     hotkey-overlay-title=null { ${msg "settings-toggle"} }
        Mod+L               hotkey-overlay-title="Lock the Screen" { ${msg "session lock"} }
        Super+Alt+L         hotkey-overlay-title=null { ${msg "session lock"} }

        XF86AudioRaiseVolume  allow-when-locked=true { ${msg "volume-up"} }
        XF86AudioLowerVolume  allow-when-locked=true { ${msg "volume-down"} }
        XF86AudioMute         allow-when-locked=true { ${msg "volume-mute"} }
        XF86MonBrightnessUp   allow-when-locked=true { ${msg "brightness-up"} }
        XF86MonBrightnessDown allow-when-locked=true { ${msg "brightness-down"} }
    }

    // Floating settings window, as Noctalia's niri guide recommends.
    window-rule {
        match app-id="dev.noctalia.Noctalia"
        open-floating true
        default-column-width { fixed 1080; }
        default-window-height { fixed 920; }
    }
  '';

  xdg.configFile."niri/config.kdl".text = lib.mkAfter ''

    // Added by noctalia/home.nix
    include "noctalia.kdl"
  '';
}
