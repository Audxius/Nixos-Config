{ inputs, lib, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./system/nvidia.nix   # needed for HDMI (wired to the RTX 3050); keeps Godot on Intel
    ./system/mullvad-tailscale.nix
    ./system/work.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    overwriteBackup = true;
    extraSpecialArgs = { inherit inputs; };
    users.audxius = import ./home;
  };

  nixpkgs.config.allowUnfree = true;
  # onlyoffice-desktopeditors still depends on gtk2, which nixpkgs now marks broken (removal planned before 27.05)
  nixpkgs.config.problems.handlers."gtk+".broken = "warn";
  nixpkgs.overlays = [
    (final: prev: { snow = final.callPackage ./pkgs/snow { }; })
    # modrinth-app: upstream AppImage instead of nixpkgs (unfree, so never cached → long source builds)
    (final: prev: { modrinth-app = final.callPackage ./pkgs/modrinth-app { }; })
    # trayscale 0.19.0 hangs on start with tailscale >= 1.104 (removed NotifyInitialNetMap
    # watch bit -> 400). Drop once nixpkgs ships >= 0.20.0.
    (final: prev: {
      trayscale = prev.trayscale.overrideAttrs (old: {
        version = "0.21.0";
        src = final.fetchFromGitHub {
          owner = "DeedleFake";
          repo = "trayscale";
          tag = "v0.21.0";
          hash = "sha256-8Wv+jLkGVpPfvEMVBpliOAJNG6/XVX93q3l9qIChVpg=";
        };
        vendorHash = "sha256-bxiloB4cJHY45nMYczEToCExj3ZlvDKqA7yYAbgGmi4=";
        # binary is installed by buildGoModule; 0.21's dist.sh has install-data for the rest
        postInstall = builtins.replaceStrings [ "dist.sh install " ] [ "dist.sh install-data " ] old.postInstall;
        # 0.21 uses puregotk, which dlopens GTK libs via pkg-config at runtime; point it at them instead
        preFixup = old.preFixup + ''
          gappsWrapperArgs+=(--set PUREGOTK_LIB_FOLDER "${final.symlinkJoin {
            name = "trayscale-puregotk-libs";
            paths = map final.lib.getLib (with final; [ libadwaita cairo gtk4 gdk-pixbuf glib graphene pango ]);
          }}/lib")
        '';
      });
    })
  ];

  # ---- Nix ----
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    warn-dirty = false;
    auto-optimise-store = true;
    download-buffer-size = 268435456;   # 256 MB, no stalls on big updates
    # prebuilt unfree packages (cache.nixos.org doesn't build them)
    extra-substituters = [ "https://nix-community.cachix.org" ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  # Weekly: keep the last 10 generations, collect the rest
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.dates = "weekly";
    clean.extraArgs = "--keep 10";
  };

  # /etc/nixos belongs to me, so editing it and `git` need no sudo
  system.activationScripts.etcNixosOwner = "chown -R audxius:users /etc/nixos";

  # ---- Boot ----
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 0;   # hold Space during boot for the menu
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.tmp.cleanOnBoot = true;

  # Single ext4 root (no separate /home or /nix subvolumes on this disk)
  fileSystems."/".options = [ "noatime" ];

  # ---- Hardware ----
  # Intel iGPU drives the desktop; nvidia.nix runs the RTX 3050 (and its HDMI
  # port) in PRIME offload. Keep nouveau off it and let it power down when idle
  hardware.graphics.enable = true;
  boot.blacklistedKernelModules = [ "nouveau" ];
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x10de", ATTR{class}=="0x030000", ATTR{power/control}="auto"
  '';

  # Xbox controllers over Bluetooth, readable by the logged-in user (uaccess
  # has to be set before 73-seat-late, so not in extraRules' 99-local)
  hardware.xpadneo.enable = true;
  services.udev.packages = [
    (pkgs.writeTextDir "lib/udev/rules.d/70-xbox-bt-uaccess.rules" ''
      SUBSYSTEM=="input", KERNEL=="event*", ATTRS{id/bustype}=="0005", ATTRS{id/vendor}=="045e", TAG+="uaccess"
    '')
  ];
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      Experimental = true;      # battery level of connected devices
      FastConnectable = true;
    };
  };

  services.fwupd.enable = true;
  services.thermald.enable = true;
  services.printing.enable = true;

  # Lenovo conservation mode: stop charging at ~80% (`snow battery full` to override)
  systemd.tmpfiles.settings."10-battery-conservation" = {
    "/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode".w.argument = "1";
  };

  # ---- Performance ----
  zramSwap = {
    enable = true;
    memoryPercent = 100;
  };
  boot.kernel.sysctl = {
    "vm.swappiness" = 180;     # zram is fast, swap to it eagerly
    "vm.page-cluster" = 0;
  };
  services.scx-loader = {
    enable = true;
    config.default_sched = "scx_lavd";    # keeps the desktop smooth under load
  };
  services.journald.settings.Journal.SystemMaxUse = "250M";

  # ---- Network ----
  networking.hostName = "wither";
  networking.hosts."192.168.8.216" = [ "budget.stronghold.home" ];
  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;

  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=audxius" ];
  };
  services.mullvad-vpn.enable = true;

  # ---- Locale ----
  time.timeZone = "Europe/Vilnius";
  i18n.defaultLocale = "en_US.UTF-8";

  # ---- Desktop ----
  services.desktopManager.plasma6.enable = true;
  services.displayManager.defaultSession = "plasma";
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    plasma-browser-integration konsole elisa kate kde-gtk-config okular
    discover qrca kmail
  ];
  programs.kde-pim.enable = false;   # no Akonadi (comes back with plasma6 otherwise)
  programs.appimage.enable = true;

  security.pam.services = {
    login.kwallet.enable = true;
    ly.kwallet.enable = true;
  };

  services.displayManager.ly = {
    enable = true;
    settings = {
      save = true;
      xsessions = "null";              # Wayland sessions only
      xinitrc = "null";
      full_color = false;
      animation = "gameoflife";
      gameoflife_fg = "0x40000003";    # bright green
      gameoflife_initial_density = 0.35;
      gameoflife_frame_delay = 8;
      gameoflife_entropy_interval = 12;
      bigclock = "en";
      clock = "%H:%M:%S";
      fg = "0x40000008";               # bright white
      bg = "0x0001";                   # black
      error_fg = "0x41000002";         # bright bold red
      clear_password = true;
      numlock = true;
    };
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Electron apps as native Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # ---- Programs ----
  programs.steam.enable = true;
  programs.nix-ld.enable = true;   # prebuilt binaries (Mason LSPs, game launchers)
  programs.ydotool.enable = true;
  programs.ssh.package = pkgs.openssh_hpn;

  # System git config: personal identity (work one in system/work.nix)
  programs.git = {
    enable = true;
    config = [{
      safe.directory = "/etc/nixos";
      user.name = "Audxius";
      user.email = "audxius@protonmail.com";
    }];
  };

  programs.zsh.enable = true;
  programs.command-not-found.enable = false;   # nix-index replaces it

  environment.systemPackages = with pkgs; [ vim snow ];

  users.users.audxius = {
    isNormalUser = true;
    description = "audxius";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "ydotool" ];
  };

  system.stateVersion = "25.05";
}
