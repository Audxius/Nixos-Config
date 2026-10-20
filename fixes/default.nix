# Temporary fixes for packages that nixpkgs (the NixOS package collection) broke.
#
# These packages come prebuilt from nixpkgs, not from this config. On 2026-10-17
# nixpkgs moved to Qt 6.12 and these stopped working, and nixpkgs hasn't fixed them
# yet. Each fix below takes nixpkgs' package and changes just the broken part.
#
# They are meant to be deleted. Each one says how to tell it's no longer needed;
# then delete it (and its .patch file here) and rebuild.
final: prev: {

  # noctalia-qs — the engine Noctalia runs on (a fork of Quickshell).
  #
  # Why:   Qt 6.12 is stricter about some C++ code in it, so it no longer compiles
  #        ("Meta Types must be fully defined"). Without this, Noctalia can't be
  #        built at all and the rebuild fails.
  # Fix:   upstream Quickshell's fix for exactly this (commit 5d5d4987), adapted to
  #        Noctalia's fork.
  # Remove when nixpkgs builds it again: the newest build on
  #        https://hydra.nixos.org/job/nixpkgs/unstable/noctalia-qs.x86_64-linux
  #        is green and dated after 2026-10-17.
  noctalia-qs = prev.noctalia-qs.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./noctalia-qs-qt6.12.patch ];
  });

  # noctalia-shell — Noctalia itself (bar, dock, notifications, launcher).
  #
  # Why:   Qt 6.12 added a built-in `Color` with the same name as Noctalia's theme
  #        palette, and Qt's wins. Every theme color comes back empty: white
  #        notifications, see-through bar, black dock. It builds fine, so this is
  #        only visible when you use it.
  # Fix:   Noctalia's own patch that renames its palette to `NColor`
  #        (github.com/noctalia-dev/noctalia/pull/4878 — written for Noctalia 4,
  #        never released because upstream moved on to Noctalia 5).
  #        Plugins installed from Noctalia's plugin manager (~/.config/noctalia/
  #        plugins) need the same rename; updating a plugin undoes it.
  # Remove when nixpkgs' noctalia-shell is newer than 4.7.7 (check with
  #        `nix eval --raw nixpkgs#noctalia-shell.version`), or when moving to
  #        Noctalia 5, which doesn't have this problem.
  noctalia-shell = prev.noctalia-shell.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./noctalia-qt6.12-ncolor.patch ];
  });

  # open-webui — the chat frontend for ollama (system/ai.nix).
  #
  # Why:   nixpkgs' package hands "--set FRONTEND_BUILD_DIR <path>" to its
  #        launcher wrapper as one argument instead of three, which current
  #        nixpkgs build tooling rejects, so it doesn't build.
  # Fix:   split that one string into its three arguments.
  # Remove when nixpkgs fixes it: `nix eval --json nixpkgs#open-webui.makeWrapperArgs`
  #        lists "--set", "FRONTEND_BUILD_DIR" and the path as separate items.
  #        (It's unfree, so Hydra doesn't build it and can't tell you.)
  open-webui = prev.open-webui.overrideAttrs (old: {
    makeWrapperArgs = builtins.concatMap (prev.lib.splitString " ") old.makeWrapperArgs;
  });

  # godot — the Godot game engine.
  #
  # Why:   Godot 4.7 needs two parts of the harfbuzz text library (raster and
  #        vector) that nixpkgs' harfbuzz doesn't include, so it no longer builds.
  # Fix:   build Godot with its own bundled copy of harfbuzz instead (a standard
  #        Godot build option). Side effect: Godot compiles on this machine after
  #        each Godot update instead of being downloaded prebuilt.
  # Remove when nixpkgs builds it again: the newest build on
  #        https://hydra.nixos.org/job/nixpkgs/unstable/godot.x86_64-linux
  #        is green and dated after 2026-10-17.
  godot = prev.godot.overrideAttrs (old: {
    sconsFlags = (old.sconsFlags or [ ]) ++ [ "builtin_harfbuzz=true" ];
  });
}
