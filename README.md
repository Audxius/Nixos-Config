# NixOS config — `wither`

My laptop's whole system as one flake: KDE Plasma as the everyday desktop,
an optional niri + Noctalia setup that can be switched on and off,
a locked-down "phone mode" user, and `snow`, a small command that manages it all.

## Everyday use: `snow`

You never have to edit files or run `nixos-rebuild` by hand for the usual stuff.
Every command that changes something rebuilds the system, and only commits +
pushes to GitHub if the rebuild worked (otherwise the file is put back).

| Command | What it does |
|---|---|
| `snow -Ss <query>` | search for a package |
| `snow -S <pkg> [<pkg>…] [--comment "why"]` | install (adds it to `home/packages.nix`) |
| `snow -R <pkg> [<pkg>…]` | remove (and its comment line) |
| `snow -Syu` | update everything (flake inputs), rebuild, commit |
| `snow features` | list the optional features and whether they're on |
| `snow toggle <feature> [on\|off]` | flip a feature — applied on the next rebuild |
| `snow rebuild` | rebuild from `/etc/nixos` (and commit pending toggles) |
| `snow test` | try the current config **without** a boot entry — if it's broken, just reboot |
| `snow edit <file>` | open a config file by name (`snow edit zsh.nix`) or path; Tab completes |
| `snow sync` | commit everything, pull, push (opens meld on conflicts) |
| `snow <git command>` | anything else goes to git in `/etc/nixos` (`snow status`, `snow log`, …) |

`/etc/nixos` belongs to `audxius`, so editing and git never need sudo — only the
rebuild does.

## Layout

```
flake.nix                  inputs + the `wither` system; picks features from features.nix
features.nix               on/off switches (edited by `snow toggle`)
hosts/wither/              this machine: its imports, hostname, hardware scan
modules/                   system settings, one topic per file
  boot.nix                   boot loader, latest kernel, zram swap
  nix.nix                    flakes, garbage collection, unfree, time zone, locale
  users.nix                  the audxius account, zsh, ydotool
  home-manager.nix           hooks ../home in as audxius's user config
  hardware.nix               bluetooth, Xbox controllers, PipeWire sound, printing
  nvidia.nix                 Intel + RTX 3050 (PRIME offload), CUDA cache, ollama
  networking.nix             NetworkManager, Tailscale, Mullvad, local host names
  mullvad-tailscale.nix      lets Tailscale through while Mullvad is connected
  desktop.nix                KDE Plasma (default session), KWallet auto-unlock
  ly.nix                     ly login screen (Game of Life, big clock)
  gaming.nix                 Steam, nix-ld libraries, Unity Hub fix
  repo.nix                   /etc/nixos ownership, system git config, `snow`
home/                      audxius's home-manager config
  default.nix                imports + small bits (JDKs for Modrinth, editor)
  packages.nix               installed apps — this is what `snow -S/-R` edits
  shell/                     zsh, bash, kitty, zellij, fastfetch
  desktop/                   Plasma (plasma-manager), GTK theme
  apps/                      Zen browser, Discord (nixcord), GIMP, Godot
features/                  optional parts, each switched in features.nix
  niri/                      niri compositor + its config
  noctalia/                  Noctalia shell
  communication/             "phone mode" user (see below)
pkgs/snow/                 the `snow` command + its tab completion
overlays/                  package tweaks: unityhub.nix, and fixes.nix (build fixes for packages
                             the latest nixpkgs broke)
patches/                   source patches used by overlays/fixes.nix
wallpapers/
```

**Where does a new setting go?** System-wide → the matching file in `modules/`
(or a new one, added to `hosts/wither/default.nix`). Just for me → `home/`.
Something you want to switch on and off → a folder in `features/` plus a line in
`features.nix` and `flake.nix`.

## Features

| Feature | What it is |
|---|---|
| `niri` | niri scrolling compositor, as an extra login session next to Plasma |
| `noctalia` | Noctalia desktop shell (bar, launcher, notifications) |
| `communication` | a second user, `communication`, that logs straight into a phone-like session: Messenger (×2), Telegram, Discord, Signal, WhatsApp and Ente as tabs, notification panel as the home screen, no way out except rebooting. Runs on niri. |

Plasma is always there and always the default session; niri only adds an entry
to the login screen.

## Networking notes

- **Tailscale** connects to the homelab (`stronghold`, 100.118.191.103).
- **Mullvad** (the app) is the VPN. `modules/mullvad-tailscale.nix` marks
  Tailscale's traffic so both work at once: internet through Mullvad, homelab
  through Tailscale. Mullvad's own DNS range (`100.64.0.0/24`) is kept inside the
  tunnel. If a Mullvad update ever breaks Tailscale while connected, its
  internal marks changed — update them in that file.

## Installing on a new machine

```sh
sudo nixos-rebuild boot --flake /etc/nixos#wither && reboot
```

For a different machine, copy `hosts/wither/` to `hosts/<name>/`, replace its
`hardware-configuration.nix` with the new machine's
(`nixos-generate-config --show-hardware-config`), and add a
`nixosConfigurations.<name>` entry in `flake.nix`.

## When something breaks

- **A rebuild fails** — `snow -S/-R/-Syu` already put the file back. For hand
  edits, the error names the file and line; `snow test` lets you try fixes
  without leaving a boot entry.
- **An update breaks one package** (it fails to build on the new nixpkgs) — fix it
  in `overlays/fixes.nix` (a patch or build flag) rather than holding it back, so
  everything stays on the latest version. Each fix there says when it can go.
- **The new system boots badly** — pick an older generation in the boot menu
  (the last 10 are kept), then fix and rebuild.
- **Old generations** are garbage-collected weekly after 14 days.
