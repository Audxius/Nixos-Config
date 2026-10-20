# ly — the text-mode login screen (Game of Life animation, big clock).
{ config, lib, pkgs, ... }:

{
  services.displayManager.ly = {
    enable = true;
    settings = {
      save = true;   # remembers the last user, and the last session per user

      # --- session list ---
      # Only Plasma (Wayland) plus enabled compositor sessions.
      # Hides "Hyprland (uwsm-managed)", every X11 session (Plasma X11 etc),
      # and ly's built-in xinitrc entry. The "shell" entry stays.
      waylandsessions = let
        dir = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
      in "${pkgs.linkFarm "ly-wayland-sessions" (
        [ { name = "plasma.desktop"; path = "${dir}/plasma.desktop"; } ]
        ++ lib.optional config.programs.hyprland.enable
          { name = "hyprland.desktop"; path = "${dir}/hyprland.desktop"; }
        ++ lib.optional config.programs.niri.enable
          { name = "niri.desktop"; path = "${dir}/niri.desktop"; }
      )}";
      xsessions = "null";
      shell = true;       # keep ly's "shell" entry (first in the list)
      xinitrc = "null";   # no "xinitrc" entry

      # --- render mode ---
      full_color = false;              # 8-color mode — TTY consoles ignore 24-bit color

      # --- animation: Conway's Game of Life ---
      animation = "gameoflife";
      gameoflife_fg = "0x40000003";        # bright green cells (0x03 green + 0x40000000 bright)
      gameoflife_initial_density = 0.35;   # 0.1 sparse .. 0.7+ chaotic
      gameoflife_frame_delay = 8;          # lower = faster (6 is the default)
      gameoflife_entropy_interval = 12;    # reseed noise so it never dies off
                                           # 0 = pure Conway (eventually stabilizes)

      # --- clock ---
      bigclock = "en";
      clock = "%H:%M:%S";

      # --- colors ---
      # 8-color codes: 0x01 black, 0x02 red, 0x03 green, 0x04 yellow,
      #                0x05 blue, 0x06 magenta, 0x07 cyan, 0x08 white
      # flags (add to the code): 0x40000000 bright, 0x01000000 bold
      fg       = "0x40000008";         # bright white text
      bg       = "0x0001";             # black
      error_fg = "0x41000002";         # bright + bold red

      # --- behavior ---
      hide_borders   = false;
      clear_password = true;
      numlock        = true;
    };
  };
}
