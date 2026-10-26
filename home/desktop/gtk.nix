{ config, pkgs, ... }:

{
  # Dark GTK to match the Aero Dark colours
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk4.theme = config.gtk.theme;
    iconTheme.name = "Windows 7 Aero";   # installed by system/aero.nix
    font = { name = "Segoe UI"; size = 9; };
    colorScheme = "dark";
    # KDE rewrites ~/.gtkrc-2.0, so keep HM's copy in XDG instead
    gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
  };
}
