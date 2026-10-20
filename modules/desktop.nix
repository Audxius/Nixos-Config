# KDE Plasma — the default desktop, whatever compositor features are on.
{ lib, pkgs, ... }:

{
  services.desktopManager.plasma6.enable = true;
  # …and stays the default session (plasma, Hyprland and niri each try to set their own)
  services.displayManager.defaultSession = lib.mkForce "plasma";

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    plasma-browser-integration
    konsole
    elisa
    kate
    kde-gtk-config
    okular
    discover
    qrca
    kmail
  ];

  # Unlock KDE Wallet automatically with the login password
  security.pam.services = {
    login.kwallet.enable = true;
    ly.kwallet.enable = true;
  };
}
