# Feature toggles — read by flake.nix. Each one is a folder in ./features.
# false = that folder isn't imported at all, so none of its packages, services
# or flake inputs are evaluated or downloaded.
#
# Managed by `snow toggle <feature> [on|off]` / `snow features`.
# Hand edits are fine, but keep the exact `  name = true;` shape (two-space
# indent, one per line) or snow won't see the line.
{
  communication = true;  # "phone mode" user (runs on niri)
  noctalia = true;       # Noctalia desktop shell (bar, launcher, notifications)
  niri = true;           # niri scrolling compositor
  lxqt = true;           # LXQt on labwc, lightest full desktop
}
