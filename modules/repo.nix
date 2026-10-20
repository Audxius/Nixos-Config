# /etc/nixos itself: owned by audxius (no sudo to edit or use git), a
# system-wide git config so root (nixos-rebuild, autoUpgrade) trusts the repo,
# and `snow`, the command that manages it (../pkgs/snow).
{ pkgs, ... }:

{
  nixpkgs.overlays = [ (final: prev: { snow = final.callPackage ../pkgs/snow { }; }) ];
  environment.systemPackages = [ pkgs.snow ];

  systemd.tmpfiles.rules = [
    "Z /etc/nixos 0755 audxius users - -"
  ];
  # tmpfiles only runs at boot — re-apply that rule on every rebuild too, so a
  # stray `sudo git` (root-owned files in .git) is fixed by the next switch.
  system.activationScripts.etcNixosOwner = {
    deps = [ "etc" ];   # after /etc/tmpfiles.d is updated
    text = "${pkgs.systemd}/bin/systemd-tmpfiles --create --prefix=/etc/nixos";
  };

  # System-level git (/etc/gitconfig): lets Nix/git trust the root-owned
  # repo and gives root an identity so autoUpgrade can commit the lock file.
  # This also installs git system-wide.
  programs.git = {
    enable = true;
    config = {
      safe.directory = "/etc/nixos";
      user.name = "Audxius";
      user.email = "audxius@protonmail.com";
      merge.tool = "meld";
      # meld lives in your user packages, root's PATH doesn't have it
      mergetool.meld.path = "/etc/profiles/per-user/audxius/bin/meld";
      mergetool.prompt = false;
      mergetool.keepBackup = false;   # no .orig litter after resolving
    };
  };
}
