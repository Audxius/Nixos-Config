{ ... }:

{
  programs.zellij = {
    enable = true;

    settings = {
      show_startup_tips = false;  # no tip screen on launch
      show_release_notes = false; # no release-notes popup after upgrades

      # Closing the kitty window kills the session instead of detaching it;
      # otherwise every closed window leaves an ~80 MB server running
      on_force_close = "quit";

      # one-line bar (tabs + mode) instead of the default tab bar + status bar
      default_layout = "compact";
      ui.pane_frames.rounded_corners = true;

      # Floraverse, to match kitty (home/shell/kitty.nix)
      theme = "floraverse";
      themes.floraverse = {
        fg = "#dbd0b9";
        bg = "#331d4c";
        black = "#0e0c15";
        red = "#cf2062";
        green = "#b3ce58";
        yellow = "#fac357";
        blue = "#40a4cf";
        magenta = "#f02aae";
        cyan = "#62caa8";
        white = "#fff5db";
        orange = "#cd751c";
      };
    };
  };
}
