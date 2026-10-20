# Syncthing: keeps folders in sync with the homelab (stronghold), which stores
# them on shulker (/mnt/shulker/<label>) and keeps the last 10 versions of each
# changed file. So the SSH keys in /etc/nixos/.env (../shell/ssh.nix) and the
# Obsidian vaults aren't lost with this laptop.
#
# This laptop's Syncthing identity is ~/.local/state/syncthing/{cert,key}.pem.
# A fresh install makes a new one: add its device ID on stronghold
# (http://100.118.191.103:8384) and share the "Secrets" folder with it.
{ ... }:

{
  services.syncthing = {
    enable = true;
    settings = {
      devices.stronghold = {
        id = "SBBSAJS-4QGB6EL-ZVIRHDQ-MIF45Z2-FLNRP22-NYDT4CR-MJGFBFY-T5SISQJ";
        addresses = [ "tcp://100.118.191.103:22000" "tcp://192.168.8.216:22000" ];
      };
      # Only /etc/nixos/.env: /etc/nixos/.stignore leaves out the rest (that's in git)
      folders.secrets = {
        label = "Secrets";
        path = "/etc/nixos";
        devices = [ "stronghold" ];
      };
      # All Obsidian vaults go in here (/mnt/shulker/Obsidian on stronghold)
      folders.obsidian = {
        label = "Obsidian";
        path = "~/Documents/Obsidian";
        devices = [ "stronghold" ];
      };
      # Only talk to the homelab directly: no public discovery, relays or usage stats
      options = {
        globalAnnounceEnabled = false;
        relaysEnabled = false;
        urAccepted = -1;
      };
    };
  };
}
