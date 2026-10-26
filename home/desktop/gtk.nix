{ config, pkgs, ... }:

{
  gtk = {
    enable = true;
    # The Aero theme (./theme.nix) only covers KDE apps (Dolphin etc.);
    # everything else is dark. There's no maintained Win7 GTK theme anyway.
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    gtk4.theme = config.gtk.theme;

    # Dark everywhere GTK looks: settings.ini and dconf (gtk-theme /
    # icon-theme / color-scheme — GTK on Wayland reads dconf). color-scheme is
    # what GTK4/libadwaita, Chromium/Electron (Discord, Obsidian) and Zen ask
    # the portal for; under Plasma the portal is pointed at it below.
    # Installed by system/aero.nix
    iconTheme.name = "Windows 7 Aero";
    font = {
      name = "Segoe UI";
      size = 9;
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

  # Under Plasma the portal's dark/light answer would come from the (light)
  # Aero colours. Ask the GTK portal first, which answers from dconf above
  # (dark); KDE still serves everything else. Rest is Plasma's default.
  xdg.configFile."xdg-desktop-portal/kde-portals.conf" = {
    force = true;
    text = ''
      [preferred]
      default=kde
      org.freedesktop.impl.portal.Settings=gtk;kde;
      org.freedesktop.impl.portal.Secret=kwallet
      org.freedesktop.impl.portal.Notification=plasmanotify
    '';
  };
}
