# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{inputs, config, pkgs, ... }:{

  imports = 
    [
      # Include the results of the hardware scan.
      ./hardware-configuration.nix
      # Home manager
      inputs.home-manager.nixosModules.home-manager
    ];

  home-manager = {
       useGlobalPkgs = true;
       useUserPackages = true;
       backupFileExtension = "backup";
       extraSpecialArgs = { inherit inputs; };
       users.audxius = import ./home-manager.nix;   
  };
 
  systemd.tmpfiles.rules = [
       "Z /etc/nixos 0755 audxius users - -"
  ];

  #users.extraGroups.docker.members = [ "audxius" ];
  #virtualisation.docker.rootless = {
  #  enable = true;
  #  setSocketVariable = true;
  #};

  #virtualisation.docker.daemon.settings = {
  #data-root = "/home/audxius/Documents/docker";
  #};
  #virtualisation.docker.enable = true;

  # System-level git (/etc/gitconfig): lets Nix/git trust the root-owned
  # repo and gives root an identity so autoUpgrade can commit the lock file.
  # This also installs git system-wide.
  programs.git = {
    enable = true;
    config = {
      safe.directory = "/etc/nixos";
      user.name = "Audxius";
      user.email = "audxius@protonmail.com";
      merge.tool = "meld";
      # meld lives in your user packages, root's PATH doesn't have it
      mergetool.meld.path = "/etc/profiles/per-user/audxius/bin/meld";
      mergetool.prompt = false;
      mergetool.keepBackup = false;   # no .orig litter after resolving
    };
  };

  programs.zsh.enable = true;   # registers zsh in /etc/shells
  users.users.audxius.shell = pkgs.zsh;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # don't list a hundred generations in the boot menu
  boot.loader.systemd-boot.configurationLimit = 10;

  # enable bluetooth
  # hardware.bluetooth.enable = true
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


  # keep 2 weeks of rollback, collect garbage weekly
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # dedupe identical store files via hardlinks
  nix.settings.auto-optimise-store = true;

  networking.hostName = "wither"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  networking.hosts = {
    "192.168.8.216" = [ "budget.stronghold.home" ];
  };

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.settings.warn-dirty = false;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Vilnius";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  
  # Auto unlock KDE wallet 
  security.pam.services = {
    login.kwallet.enable = true;
    ly.kwallet.enable = true;
  };

  # Enable the KDE Plasma Desktop Environment.
  services.desktopManager.plasma6.enable = true;
  
  services.tailscale = {
    enable = true;
    extraSetFlags = [ "--operator=audxius" ];
  };

  services.displayManager.ly = {
  enable = true;
  settings = {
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

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."audxius" = {
    isNormalUser = true;
    description = "audxius";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    vim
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
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  
  # This makes it so the system auto upgrades, the source of the upgrades is the unstable version currently for bleeding edge updates so it's keeping up with arch i think
  system.autoUpgrade = {
    enable = true;
    flake = "/etc/nixos";  # or wherever your flake lives
    flags = [ "--commit-lock-file" ];  # updates all flake inputs; --update-input is deprecated
    dates = "daily";
  };

  #system.autoUpgrade.channel = "https://channels.nixos.org/nixos-unstable";
  system.stateVersion = "25.05";
}
