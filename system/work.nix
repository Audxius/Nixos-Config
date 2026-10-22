# Peplink work: Docker for building firmware with buildlab (the `buildlab`
# command, ../home/apps/buildlab.nix), and the work git identity in work repos.
{ lib, pkgs, ... }:

{
  # Rootful Docker: buildlab creates a user with your UID inside the container,
  # so the build files on the laptop end up owned by you
  virtualisation.docker.enable = true;
  # Not started at boot: docker.socket starts it on the first `docker` command
  virtualisation.docker.enableOnBoot = false;
  users.users.audxius.extraGroups = [ "docker" ];

  # Commits in Peplink repos use the work name and email (Gerrit rejects others);
  # everywhere else stays Audxius. mkAfter: has to come after the personal
  # identity in /etc/gitconfig to win (configuration.nix).
  programs.git.config = let
    work = pkgs.writeText "git-work-identity" ''
      [user]
        name = Audrius Barauskis
        email = audrius.barauskis@peplink.com
    '';
  in lib.mkAfter [{
    includeIf = {
      "hasconfig:remote.*.url:ssh://gerrit.peplink.com:29418/**".path = "${work}";
      "hasconfig:remote.*.url:ssh://*@gerrit.peplink.com:29418/**".path = "${work}";
      "hasconfig:remote.*.url:git@gitlab.peplink.com:*/**".path = "${work}";
      "hasconfig:remote.*.url:ssh://git@gitlab.peplink.com/**".path = "${work}";
    };
  }];
}
