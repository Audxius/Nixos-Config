# NixOS config — `wither`

KDE Plasma laptop with a Windows 7 Aero theme, plus an optional niri +
Noctalia session. Managed with `snow`.

## snow

| Command | |
|---|---|
| `snow -Ss <query>` | search packages |
| `snow -S <pkg>…` | install (adds to `home/packages.nix`) |
| `snow -R <pkg>…` | remove |
| `snow -Syu` | update everything |
| `snow rebuild` | rebuild |
| `snow features` | list features |
| `snow toggle <feature> [on\|off]` | switch a feature (applied on next rebuild) |
| `snow edit <file>` | edit a config file by name or path |
| `snow battery [full\|save]` | charge to 100% / stop at ~80% (the default on boot) |
| `snow <git command>` | anything else runs as git in `/etc/nixos` |

Changes rebuild the system and are committed + pushed only if the rebuild
works; otherwise the file is put back.

## Layout

```
flake.nix                    inputs + the wither system
features.nix                 on/off switches for ./features
configuration.nix            the system
hardware-configuration.nix   hardware scan
system/
  aero.nix                     Aero theme packages (applied in home/desktop/plasma.nix)
  mullvad-tailscale.nix        Tailscale through Mullvad
  work.nix                     Docker + work git identity
  nvidia.nix                   Intel + RTX 3050 (currently off)
home/                        user config; packages.nix is what snow -S/-R edits
features/
  niri/                        niri session
  noctalia/                    Noctalia shell for niri
pkgs/snow/                   the snow command
wallpapers/
```

A new feature = a folder in `features/` plus a `name = true;` line in
`features.nix`.

## Branches

- `communication` — the "phone mode" user (locked-down niri session with
  Messenger, Telegram, Discord, Signal, WhatsApp, Ente) as its own config.
- `rewrite` — a fresh, no-flakes install (system `goelm`) being built up
  from scratch.

## Switching between `main` and `rewrite`

Commit or stash first, then rebuild with `boot` and reboot (swapping whole
desktops live with `switch` gets messy). If the generation you want is still
in the boot menu, just pick it there instead.

To `rewrite` (from this system):

```sh
git switch rewrite
sudo nixos-rebuild boot -I nixos-config=/etc/nixos/configuration.nix
```

The `-I` is needed because a flake-built system has no `nixos-config` in
`NIX_PATH`.

Back to `main` (from `goelm`, which has flakes off):

```sh
git switch main
sudo nixos-rebuild boot --flake /etc/nixos#wither --option experimental-features 'nix-command flakes'
```

## Install

```sh
sudo nixos-rebuild boot --flake /etc/nixos#wither && reboot
```
