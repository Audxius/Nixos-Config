# Work (Peplink) SSH hosts. Their keys come from /etc/nixos/.env.work and are
# written to ~/.ssh/work/ (see ./ssh.nix), apart from the personal ones.
{ ... }:

{
  programs.ssh.settings = {
    # Every work host uses the work key, and only that: no personal keys are
    # offered to work servers, and the work key isn't offered anywhere else.
    # (Matches the name as typed, so the short ra* aliases are listed too.)
    "*.peplink.com ra ra-*" = {
      IdentityFile = "~/.ssh/work/new_id_ed25519";
      IdentitiesOnly = "yes";
      AddKeysToAgent = "yes";
    };
    # And the other way around: once the work key is in the SSH agent, don't
    # offer it to everything else (homelab, GitHub, ...); they get the personal key.
    "* !*.peplink.com !ra !ra-*" = {
      IdentityFile = "~/.ssh/id_ed25519";
      IdentitiesOnly = "yes";
    };

    "gerrit.peplink.com" = { User = "audrius.barauskis"; Port = 29418; };
    "gitlab.peplink.com" = { User = "git"; };
    "keyservice.pepos.peplink.com" = { User = "fwsign"; };

    ra = { HostName = "ra.peplink.com"; Port = 51222; User = "audrius.barauskis"; ForwardAgent = "yes"; };
    ra-ap = { HostName = "ra-ap.peplink.com"; Port = 51222; User = "audrius.barauskis"; };
    ra-eu = { HostName = "ra-eu.peplink.com"; User = "audrius.barauskis"; };
    ra-na = { HostName = "ra-na.peplink.com"; User = "audrius.barauskis"; };
    ra-na2 = { HostName = "ra-na2.peplink.com"; User = "audrius.barauskis"; };
  };

  # The work key has a passphrase, so its public half can't be derived without
  # it; it's not secret, so it lives here (buildlab uses it to check the agent)
  home.file.".ssh/work/new_id_ed25519.pub".text =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICs/x6mgZPuzvd5joNbcEnTLm/pXJTsi/GMyJWhOTzEs audrius.barauskis@peplink.com\n";
}
