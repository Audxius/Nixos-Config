# Feature toggles — read by flake.nix.
# false = that folder isn't imported at all, so none of its packages, services
# or flake inputs are evaluated or downloaded.
#
# Managed by `snow toggle <feature> [on|off]` / `snow features`.
# Hand edits are fine, but keep the exact `  name = true;` shape (two-space
# indent, one per line) or snow won't see the line.
{
  hyprland = true;       # ./hyprland      — Hyprland compositor
  caelestia = false;      # ./caelestia     — caelestia shell for audxius (needs hyprland)
  communication = true;  # ./communication — "phone mode" user (runs on Hyprland, else niri)
  noctalia = true;
  niri = true;
}
