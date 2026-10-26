# Temporary fixes for packages that nixpkgs (the NixOS package collection) broke.
#
# These packages come prebuilt from nixpkgs, not from this config. On 2026-10-17
# nixpkgs moved to Qt 6.12 and these stopped working, and nixpkgs hasn't fixed them
# yet. Each fix below takes nixpkgs' package and changes just the broken part.
#
# They are meant to be deleted. Each one says how to tell it's no longer needed;
# then delete it (and its .patch file here) and rebuild.
final: prev: {
  # Nothing to fix right now.
}
