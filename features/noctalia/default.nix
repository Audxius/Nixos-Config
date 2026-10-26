# Noctalia shell (bar, launcher, notifications) for the niri session
{ lib, pkgs, ... }:

let
  noctalia = lib.getExe pkgs.noctalia;

  # `msg "panel-toggle launcher"` -> spawn "<noctalia>" "msg" "panel-toggle" "launcher";
  msg = cmd: "spawn ${lib.concatMapStringsSep " " (a: ''"${a}"'') ([ noctalia "msg" ] ++ lib.splitString " " cmd)};";

  # Validated at build time, so a typo fails the rebuild instead of the shell
  settings = (pkgs.formats.toml { }).generate "config.toml" (import ./settings.nix { inherit pkgs; });
  config = pkgs.runCommand "noctalia-config.toml" { } ''
    ${noctalia} config validate ${settings}
    cp ${settings} $out
  '';
in
{
  home-manager.users.audxius = {
    home.packages = [ pkgs.noctalia ];

    # Started by niri only, not in Plasma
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

    # GUI changes go to ~/.local/state/noctalia/settings.toml
    xdg.configFile."noctalia/config.toml".source = config;

    xdg.configFile."niri/config.kdl".text = lib.mkAfter ''

      include "noctalia.kdl"
    '';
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

      window-rule {
          match app-id="dev.noctalia.Noctalia"
          open-floating true
          default-column-width { fixed 1080; }
          default-window-height { fixed 920; }
      }
    '';
  };
}
