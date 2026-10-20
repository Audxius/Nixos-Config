# overlays/fixes.nix — small build fixes for packages a nixpkgs update broke.
#
# Everything stays on the latest nixpkgs; these only patch what doesn't build yet.
# Each one says when it can go: delete it, `snow test`, and if that builds, it's no
# longer needed.
final: prev: {
  # nixpkgs 2026-10-17 moved to Qt 6.12, which rejects Quickshell's opaque-pointer
  # properties ("Meta Types must be fully defined"). Upstream Quickshell fixed it in
  # 5d5d4987 ("use MOC includes instead of opaque pointer definitions"); this is that
  # commit adapted to Noctalia's fork. Drop once noctalia-qs > 0.0.12 builds.
  noctalia-qs = prev.noctalia-qs.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../patches/noctalia-qs-qt6.12.patch ];
  });

  # Qt 6.12 added its own QML `Color` type, which shadows Noctalia's `Color` theme
  # singleton: every theme color came back undefined (white notifications,
  # see-through bar, black dock). Upstream PR noctalia-dev/noctalia#4878 renames it
  # to NColor (made for the v4 branch, never merged — upstream moved on to v5).
  # Drop when nixpkgs' noctalia-shell is past 4.7.7 or we switch to Noctalia v5.
  noctalia-shell = prev.noctalia-shell.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../patches/noctalia-qt6.12-ncolor.patch ];
  });

  # Godot 4.7 asks pkg-config for harfbuzz-raster/-vector, which nixpkgs' harfbuzz
  # doesn't build; use Godot's bundled harfbuzz instead. Drop once nixpkgs' godot
  # builds without it.
  godot = prev.godot.overrideAttrs (old: {
    sconsFlags = (old.sconsFlags or [ ]) ++ [ "builtin_harfbuzz=true" ];
  });
}
