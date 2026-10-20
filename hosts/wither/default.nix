# wither — the laptop. Everything shared lives in ../../modules; optional
# desktops/shells come from ../../features, switched in ../../features.nix.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/boot.nix
    ../../modules/nix.nix
    ../../modules/repo.nix
    ../../modules/users.nix
    ../../modules/home-manager.nix
    ../../modules/hardware.nix
    ../../modules/nvidia.nix
    ../../modules/networking.nix
    ../../modules/mullvad-tailscale.nix
    ../../modules/desktop.nix
    ../../modules/ly.nix
    ../../modules/gaming.nix
  ];

  networking.hostName = "wither";

  # Release the system was first installed with — leave as is
  system.stateVersion = "25.05";
}
