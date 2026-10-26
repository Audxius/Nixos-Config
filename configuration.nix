{ inputs, config, lib, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    # ./system/nvidia.nix   # off for now: its Vulkan driver crashes the Godot editor
    ./system/mullvad-tailscale.nix
    ./system/work.nix
    ./system/aero.nix
    # Home manager
    inputs.home-manager.nixosModules.home-manager
  ];

  # Optional parts (./features) are toggled in features.nix (`snow toggle`),
  # not imported here.

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    # Replace an existing *.backup instead of failing activation with
    # "… would be clobbered" (the recurring gtk/.backup failures).
    overwriteBackup = true;
    extraSpecialArgs = { inherit inputs; };
    users.audxius = import ./home;
  };

  nixpkgs.overlays = [
    # Temporary fixes for packages the latest nixpkgs broke (each says when it can go)
    (import ./fixes)
    # `snow`, the command that manages this config (./pkgs/snow)
    (final: prev: { snow = final.callPackage ./pkgs/snow { }; })
  ];

  # Lets prebuilt (non-Nix) binaries find the usual libraries (game launchers,
  # language servers Zed downloads, ...)
  programs.nix-ld.enable = true;

  # Xbox controllers over Bluetooth: driver + let the logged-in user read them
  hardware.xpadneo.enable = true;
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "xbox-bt-evdev-uaccess";
      destination = "/lib/udev/rules.d/70-xbox-bt-evdev-uaccess.rules";
      text = ''
        SUBSYSTEM=="input", KERNEL=="event*", ATTRS{id/bustype}=="0005", ATTRS{id/vendor}=="045e", TAG+="uaccess"
      '';
    })
  ];

  # Makes it so the /etc/nixos folder doesn't require sudo
  systemd.tmpfiles.rules = [
    "Z /etc/nixos 0755 audxius users - -"
  ];
  # tmpfiles only runs at boot — re-apply that rule on every rebuild too, so a
  # stray `sudo git` (root-owned files in .git) is fixed by the next switch.
  system.activationScripts.etcNixosOwner = {
    deps = [ "etc" ];   # after /etc/tmpfiles.d is updated
    text = "${pkgs.systemd}/bin/systemd-tmpfiles --create --prefix=/etc/nixos";
  };

  # Enables steam
  programs.steam.enable = true;

  # System-level git (/etc/gitconfig): lets git trust the repo even as root,
  # and installs git system-wide. A list, so the order is kept: the work
  # identity (system/work.nix) comes after this and wins in work repos.
  programs.git = {
    enable = true;
    config = [{
      safe.directory = "/etc/nixos";
      user.name = "Audxius";
      user.email = "audxius@protonmail.com";
    }];
  };

  # HPN-SSH instead of plain OpenSSH: same ssh/scp/sftp commands, but much
  # faster big transfers over high-latency links (bigger, self-tuning buffers)
  programs.ssh.package = pkgs.openssh_hpn;

  programs.zsh.enable = true;   # registers zsh in /etc/shells
  # NixOS's own handler needs channels; nix-index (home/shell/zsh.nix) replaces it
  programs.command-not-found.enable = false;
  users.users.audxius.shell = pkgs.zsh;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # With system/nvidia.nix off, keep nouveau off the RTX 3050 too, so the
  # Intel iGPU is the only GPU anything sees.
  boot.blacklistedKernelModules = [ "nouveau" ];
  hardware.graphics.enable = true;   # was set in system/nvidia.nix
  # With no driver bound, the 3050 stays fully powered unless runtime PM is
  # allowed on it — "auto" lets it drop to D3cold (saves battery and heat)
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", ATTR{power/control}="auto"
  '';

  # Don't list a hundred generations in the boot menu
  boot.loader.systemd-boot.configurationLimit = 10;
  # Boot straight in; hold Space during boot to get the menu
  boot.loader.timeout = 0;

  # Don't write a timestamp on every file read (fewer SSD writes)
  fileSystems = lib.genAttrs [ "/" "/home" "/nix" ] (_: {
    options = [ "noatime" ];
  });

  # Clean temp on boot
  boot.tmp.cleanOnBoot = true;

  # enable bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        # Shows battery charge of connected devices on supported
        # Bluetooth adapters. Defaults to 'false'.
        Experimental = true;
        # When enabled other devices can connect faster to us, however
        # the tradeoff is increased power consumption. Defaults to
        # 'false'.
        FastConnectable = true;
      };
      Policy = {
        # Enable all controllers when they are found. This includes
        # adapters present on start as well as adapters that are plugged
        # in later on. Defaults to 'true'.
        AutoEnable = true;
      };
    };
  };

  # Weekly cleanup: keep only the last 10 generations (system, home-manager and
  # user profiles), then collect garbage. Matches the 10 boot menu entries.
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 10";
    };
  };

  # dedupe identical store files via hardlinks
  nix.settings.auto-optimise-store = true;

  networking.hostName = "wither";

  networking.hosts = {
    "192.168.8.216" = [ "budget.stronghold.home" ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.warn-dirty = false;
  # 256 MB instead of 1 MB: no "download buffer is full" stalls on big updates
  nix.settings.download-buffer-size = 268435456;

  # cache.nixos.org never builds unfree packages, so things like modrinth-app
  # used to compile from source on every update. nix-community's cache has them
  # prebuilt.
  nix.settings.extra-substituters = [ "https://nix-community.cachix.org" ];
  nix.settings.extra-trusted-public-keys = [
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  ];

  # Enable networking
  networking.networkmanager.enable = true;
  # Nothing here needs the network up before login; this held boot ~6s
  systemd.services.NetworkManager-wait-online.enable = false;

  # Firmware/BIOS updates from LVFS (`fwupdmgr refresh && fwupdmgr update`)
  services.fwupd.enable = true;
  # Intel thermal management (keeps the CPU from hitting hard throttling)
  services.thermald.enable = true;

  # Lenovo conservation mode: stop charging at ~80% to slow battery wear while
  # plugged in. `snow battery full` before a trip for a full charge.
  systemd.tmpfiles.settings."10-battery-conservation" = {
    "/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode".w.argument = "1";
  };

  # Set your time zone.
  time.timeZone = "Europe/Vilnius";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Auto unlock KDE wallet
  security.pam.services = {
    login.kwallet.enable = true;
    ly.kwallet.enable = true;
  };

  # Enable the KDE Plasma Desktop Environment. The default session is the
  # Aero one, set in ./system/aero.nix.
  services.desktopManager.plasma6.enable = true;
  # KDE's push-notification relay (NeoChat/Tokodon) hangs off
  # graphical-session.target, so it also ran under niri. Plasma only.
  systemd.user.services.kunifiedpush-distributor.unitConfig.ConditionEnvironment =
    "XDG_CURRENT_DESKTOP=KDE";

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=audxius" ];
  };

  # Runs mullvad-daemon; the CLI and GUI talk to it.
  # ./system/mullvad-tailscale.nix lets Tailscale through while it's connected.
  services.mullvad-vpn.enable = true;

  services.displayManager.ly = {
    enable = true;
    settings = {
      save = true;   # remembers the last user, and the last session per user

      # --- session list ---
      # Aero (./system/aero.nix), plain Plasma as a fallback, plus niri
      # when it's enabled. Hides every X11 session (Plasma X11 etc),
      # and ly's built-in xinitrc entry. The "shell" entry stays.
      waylandsessions = let
        dir = "${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
      in "${pkgs.linkFarm "ly-wayland-sessions" (
        [
          { name = "aerothemeplasma.desktop"; path = "${dir}/aerothemeplasma.desktop"; }
          { name = "plasma.desktop"; path = "${dir}/plasma.desktop"; }
        ]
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

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enabling zram
  zramSwap = {
    enable = true;
    memoryPercent = 100;   # zram device sized at 100% of RAM
  };
  # zram is compressed RAM, far faster than disk: swap to it eagerly, and one
  # page at a time (readahead only helps real disks)
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
    "vm.page-cluster" = 0;
  };

  # Cap the systemd journal (it had grown past 1 GB)
  services.journald.settings.Journal.SystemMaxUse = "250M";

  # sched_ext scheduler tuned for interactive use: keeps the desktop smooth
  # under load. Off with `enable = false` if anything feels worse.
  services.scx = {
    enable = true;
    scheduler = "scx_lavd";
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.ydotool.enable = true;
  users.users."audxius" = {
    isNormalUser = true;
    description = "audxius";
    extraGroups = [ "networkmanager" "wheel" "ydotool" ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Electron/Chromium apps (Obsidian, VSCode, Discord, ...) run as native
  # Wayland instead of blurry XWayland under niri's scaling
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    vim
    snow
  ];

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    plasma-browser-integration
    konsole
    elisa
    kate
    kde-gtk-config
    okular
    discover
    qrca
    kmail
  ];

  # plasma6 turns this on by default: kmail/kontact/merkuro plus Akonadi,
  # which spins up a private MariaDB and ~15 agents at login. Excluding
  # kmail above isn't enough — this pulls it back in.
  programs.kde-pim.enable = false;

  system.stateVersion = "25.05";
}
