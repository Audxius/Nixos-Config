{ config, pkgs, ... }:

{
  gtk = {
    enable = true;
    theme = {
      name = "Breeze-Dark";
      package = pkgs.kdePackages.breeze-gtk;
    };
    gtk4.theme = config.gtk.theme;

    # KDE imperatively rewrites ~/.gtkrc-2.0, colliding with HM's copy on
    # every activation. Park HM's gtk2 config in XDG instead — GTK2 apps
    # find it via the GTK2_RC_FILES env var that HM sets.
    gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
  };
}
