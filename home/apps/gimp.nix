{ pkgs, lib, inputs, ... }:

let
  gimpDir = "3.2";
  src     = inputs.photogimp;
  sizes   = [ "16x16" "32x32" "48x48" "64x64" "128x128" "512x512" ];
in
{
  home.packages = [
    (pkgs.gimp-with-plugins.override {
      plugins = with pkgs.gimpPlugins; [ gmic ];
    })
  ];

  xdg.desktopEntries."org.gimp.GIMP" = {
    name = "PhotoGIMP";
    genericName = "Image Editor";
    exec = "gimp %U";
    icon = "org.gimp.GIMP";
    terminal = false;
    type = "Application";
    categories = [ "Graphics" "2DGraphics" "RasterGraphics" "GTK" ];
    mimeType = [ "image/png" "image/jpeg" "image/gif" "image/x-xcf" "image/webp" ];
    settings.StartupWMClass = "gimp";
  };

  xdg.dataFile = builtins.listToAttrs (map (s: {
    name = "icons/hicolor/${s}/apps/org.gimp.GIMP.png";
    value.source = "${src}/.local/share/icons/hicolor/${s}/apps/photogimp.png";
  }) sizes) // {
    "icons/hicolor/index.theme".source =
      "${pkgs.hicolor-icon-theme}/share/icons/hicolor/index.theme";
  };

  home.activation.photogimp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="$HOME/.config/GIMP/${gimpDir}"
    run cp -rT --remove-destination "${src}/.config/GIMP/3.0" "$dst"
    run chmod -R u+w "$dst"
    # Force dark theme + Photoshop-like symbolic icons in the writable gimprc:
    run sed -i '/^(theme /d; /^(theme-color-scheme /d; /^(icon-theme /d; /^(prefer-symbolic-icons /d' "$dst/gimprc"
    run tee -a "$dst/gimprc" >/dev/null <<'EOF'
(theme "Default")
(theme-color-scheme dark)
(icon-theme "Symbolic")
(prefer-symbolic-icons yes)
EOF
  '';

  home.activation.gimpIconCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.gtk3}/bin/gtk-update-icon-cache -f -t \
      "$HOME/.local/share/icons/hicolor" 2>/dev/null || true
  '';
}
