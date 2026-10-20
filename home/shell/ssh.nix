# SSH: the hosts are declared here. The private keys are not (they'd end up in
# the world-readable nix store and on GitHub); they live in /etc/nixos/.env,
# which git ignores and Syncthing keeps in sync with the homelab
# (../apps/syncthing.nix), and get written to ~/.ssh at login and whenever that
# file changes.
#
# .env format, one variable per key, named SSH_KEY_<file name in ~/.ssh>:
#   SSH_KEY_id_ed25519="-----BEGIN OPENSSH PRIVATE KEY-----
#   ...
#   -----END OPENSSH PRIVATE KEY-----"
{ pkgs, ... }:

let
  writeKeys = pkgs.writeShellApplication {
    name = "ssh-keys-from-env";
    runtimeInputs = [ pkgs.openssh ];
    text = ''
      env=/etc/nixos/.env
      [ -f "$env" ] || { echo "$env not synced yet"; exit 0; }
      # shellcheck source=/dev/null
      . "$env"
      umask 077
      mkdir -p "$HOME/.ssh"
      for var in $(compgen -v SSH_KEY_); do
        file="$HOME/.ssh/''${var#SSH_KEY_}"
        printf '%s\n' "''${!var}" > "$file"
        ssh-keygen -y -f "$file" > "$file.pub"
        echo "wrote $file"
      done
    '';
  };
in
{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      stronghold = { HostName = "100.118.191.103"; User = "audxius"; };      # homelab, over Tailscale
      stronghold-lan = { HostName = "192.168.8.216"; User = "audxius"; };    # homelab, at home
      minecraft = { HostName = "46.202.189.182"; User = "root"; };           # Minecraft server
    };
  };

  systemd.user.services.ssh-keys = {
    Unit.Description = "Write SSH keys from /etc/nixos/.env to ~/.ssh";
    Service = {
      Type = "oneshot";
      ExecStart = "${writeKeys}/bin/ssh-keys-from-env";
    };
    Install.WantedBy = [ "default.target" ];
  };

  # Re-run it when Syncthing brings a new .env
  systemd.user.paths.ssh-keys = {
    Path.PathChanged = "/etc/nixos/.env";
    Install.WantedBy = [ "default.target" ];
  };
}
