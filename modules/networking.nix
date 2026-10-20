# Network, VPNs and local host names.
{ ... }:

{
  networking.networkmanager.enable = true;

  networking.hosts = {
    "192.168.8.216" = [ "budget.stronghold.home" ];
  };

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=audxius" ];
  };

  # Runs mullvad-daemon; the CLI (and Noctalia's mullvad plugin) talk to it.
  # ./mullvad-tailscale.nix lets Tailscale through while it's connected.
  services.mullvad-vpn.enable = true;
}
