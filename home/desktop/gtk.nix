{ config, pkgs, ... }:

{
  gtk = {
    enable = true;
    theme = {
      name = "Breeze-Dark";
      package = pkgs.kdePackages.breeze-gtk;
    };
    gtk4.theme = config.gtk.theme;

    # Dark everywhere GTK looks: settings.ini (prefer-dark) and dconf
    # (gtk-theme / icon-theme / color-scheme — GTK on Wayland reads dconf).
    # Writing them here also overwrites the stale dconf values the (removed)
    # caelestia shell left behind (adw-gtk3-dark / Papirus, neither installed). color-scheme is
    # what GTK4/libadwaita, Chromium/Electron and Zen ask the portal for under
    # Hyprland; Plasma answers that from its own (Breeze Dark) settings.
    iconTheme = {
      name = "breeze-dark";
      package = pkgs.kdePackages.breeze-icons;
    };
    colorScheme = "dark";

    # Makes home-manager own ~/.config/gtk-3.0/gtk.css again, replacing the
    # colour file the (removed) caelestia shell used to write there.
    gtk3.extraCss = "/* managed by home-manager (home/desktop/gtk.nix) */";

    # KDE imperatively rewrites ~/.gtkrc-2.0, colliding with HM's copy on
    # every activation. Park HM's gtk2 config in XDG instead — GTK2 apps
    # find it via the GTK2_RC_FILES env var that HM sets.
    gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";
  };
}
