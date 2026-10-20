# Boot loader, kernel and swap.
{ pkgs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;   # don't list a hundred generations in the boot menu
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Compressed swap in RAM, sized at 100% of RAM
  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };
}
