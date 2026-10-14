# kded outside Plasma: no bluedevil.
#
# Dolphin / KIO (deleting a file, opening an sftp:// file, …) D-Bus-start
# KDE's kded6 in niri and Hyprland sessions too, and kded loads bluedevil,
# which on load forces the Bluetooth adapter to the on/off state it saved in
# ~/.config/bluedevilglobalrc. That state is stale outside Plasma (Noctalia's
# toggles aren't recorded while kded isn't running), so Bluetooth flipped at
# random and Noctalia popped a "Bluetooth enabled/disabled" toast.
#
# Fix: a user-level D-Bus service file (it wins over the system one) starts
# kded through a wrapper that, outside Plasma, puts a kded5rc with bluedevil's
# autoload off in front of XDG_CONFIG_DIRS. (kded6 still reads "kded5rc".)
# Plasma is untouched: there kded runs as plasma-kded6.service anyway, and the
# wrapper passes straight through when XDG_CURRENT_DESKTOP is KDE.
{ pkgs, ... }:

let
  kded = pkgs.kdePackages.kded;

  noBluedevil = pkgs.writeTextDir "kded5rc" ''
    [Module-bluedevil]
    autoload=false
  '';

  kdedWrapper = pkgs.writeShellScript "kded6-session-aware" ''
    case ":$XDG_CURRENT_DESKTOP:" in
      *:KDE:*) ;;
      *) export XDG_CONFIG_DIRS="${noBluedevil}''${XDG_CONFIG_DIRS:+:$XDG_CONFIG_DIRS}" ;;
    esac
    exec ${kded}/bin/kded6 "$@"
  '';
in
{
  xdg.dataFile."dbus-1/services/org.kde.kded6.service".text = ''
    [D-BUS Service]
    Name=org.kde.kded6
    Exec=${kdedWrapper}
  '';
}
