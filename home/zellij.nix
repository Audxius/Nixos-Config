{ ... }:

{
  programs.zellij = {
    enable = true;

    settings = {
      show_startup_tips = false;  # no tip screen on launch
      show_release_notes = false; # no release-notes popup after upgrades
    };
  };
}
