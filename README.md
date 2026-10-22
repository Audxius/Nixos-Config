# NixOS config — `wither`

KDE Plasma laptop, with an optional niri + Noctalia session and a "phone mode"
user. Managed with `snow`.

## snow

| Command | |
|---|---|
| `snow -Ss <query>` | search packages |
| `snow -S <pkg>…` | install (adds to `home/packages.nix`) |
| `snow -R <pkg>…` | remove |
| `snow -Syu` | update everything |
| `snow features` | list features |
| `snow toggle <feature> [on\|off]` | switch a feature (applied on next rebuild) |
| `snow rebuild` | rebuild |
| `snow edit <file>` | edit a config file by name or path |
| `snow battery [full\|save]` | show / set the charge limit (full = 100%, save = ~80%, the default on boot) |
| `snow <git command>` | anything else runs as git in `/etc/nixos` |

Changes rebuild the system and are committed + pushed only if the rebuild works;
otherwise the file is put back.

## Layout

```
flake.nix                    inputs + the wither system
features.nix                 on/off switches
configuration.nix            the system
hardware-configuration.nix   hardware scan
system/                      parts of the system config:
  nvidia.nix                   Intel + RTX 3050
  mullvad-tailscale.nix        Tailscale through Mullvad
home/                        user config; packages.nix is what snow -S/-R edits
features/                    niri, noctalia, communication
pkgs/snow/                   the snow command
fixes/                       temporary fixes for packages nixpkgs broke (+ their patches)
wallpapers/
```

System settings go in `configuration.nix`, personal ones in `home/`, switchable
ones in `features/` (plus a line in `features.nix` and `flake.nix`).

## Features

- **niri** — niri compositor, an extra login session next to Plasma
- **noctalia** — Noctalia shell (bar, launcher, notifications) for niri
- **communication** — a second user that logs straight into a phone-like niri
  session: Messenger ×2, Telegram, Discord, Signal, WhatsApp, Ente

## Notes

- `system/mullvad-tailscale.nix` lets Tailscale (homelab) work while Mullvad is
  connected. If a Mullvad update breaks that, its firewall marks changed.
- If an update breaks a package, fix it in `fixes/` instead of
  holding it back. Each fix says when it can be removed.

## Install

```sh
sudo nixos-rebuild boot --flake /etc/nixos#wither && reboot
```
