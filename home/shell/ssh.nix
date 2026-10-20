# SSH: the hosts are declared here. The private keys are not (they'd end up in
# the world-readable nix store and on GitHub); they live in /etc/nixos/.env,
# which git ignores and Syncthing keeps in sync with the homelab
# (../apps/syncthing.nix), and get written to ~/.ssh at login and whenever that
# file changes. Work keys are kept apart: /etc/nixos/.env.work -> ~/.ssh/work/
# (hosts in ./ssh-work.nix).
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
      umask 077
      # $1: the .env file, $2: the folder its keys go to. In a subshell so the
      # keys of one file never end up in the other's folder.
      write() (
        [ -f "$1" ] || { echo "$1 not there (yet)"; exit 0; }
        # shellcheck source=/dev/null
        . "$1"
        mkdir -p "$2"
        for var in ''${!SSH_KEY_@}; do
          file="$2/''${var#SSH_KEY_}"
          printf '%s\n' "''${!var}" > "$file"
          # The .pub can only be made without a passphrase (protected keys get
          # theirs from the config, e.g. ./ssh-work.nix)
          if pub=$(ssh-keygen -y -P "" -f "$file" 2>/dev/null); then
            printf '%s\n' "$pub" > "$file.pub"
            echo "wrote $file"
          else
            echo "wrote $file (passphrase-protected, so no .pub made)"
          fi
        done
      )
      write /etc/nixos/.env "$HOME/.ssh"
      write /etc/nixos/.env.work "$HOME/.ssh/work"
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
    Unit.Description = "Write SSH keys from /etc/nixos/.env(.work) to ~/.ssh";
    Service = {
      Type = "oneshot";
      ExecStart = "${writeKeys}/bin/ssh-keys-from-env";
    };
    Install.WantedBy = [ "default.target" ];
  };

  # Re-run it when either file changes (e.g. Syncthing brings a new .env)
  systemd.user.paths.ssh-keys = {
    Path.PathChanged = [ "/etc/nixos/.env" "/etc/nixos/.env.work" ];
    Install.WantedBy = [ "default.target" ];
  };
}
