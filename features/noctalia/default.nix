# features/noctalia/default.nix — optional Noctalia shell for audxius.
#
# Toggled from features.nix (`snow toggle noctalia`).
{ ... }:

{
  home-manager.users.audxius.imports = [ ./home.nix ];
}
