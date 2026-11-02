# GIMP with G'MIC, set up with PhotoGIMP (Photoshop-like layout and shortcuts)
{ pkgs, lib, inputs, ... }:

{
  home.packages = [
    (pkgs.gimp-with-plugins.override { plugins = [ pkgs.gimpPlugins.gmic ]; })
  ];

  # PhotoGIMP's config, copied (GIMP needs it writable), forced dark
  home.activation.photogimp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dst="$HOME/.config/GIMP/3.2"
    run mkdir -p "$(dirname "$dst")"
    run cp -rT --remove-destination "${inputs.photogimp}/.config/GIMP/3.0" "$dst"
    run chmod -R u+w "$dst"
    run sed -i '/^(theme /d; /^(theme-color-scheme /d; /^(icon-theme /d; /^(prefer-symbolic-icons /d' "$dst/gimprc"
    run tee -a "$dst/gimprc" >/dev/null <<'GIMPRC'
(theme "Default")
(theme-color-scheme dark)
(icon-theme "Symbolic")
(prefer-symbolic-icons yes)
GIMPRC
  '';
}
