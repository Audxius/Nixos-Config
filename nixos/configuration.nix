{ inputs, lib, config, pkgs, ...}: {
  # You can import other NixOS modules here
  imports = [
     # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./nordvpn-tailscale.nix
  ];

  # Use the GRUB 2 boot loader.
  #boot.loader.grub.enable = true;
  #boot.loader.grub.device = "/dev/sda";
  #boot.loader.grub.useOSProber = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelParams = [ "quiet" ];
  boot.consoleLogLevel = 0;

  # Use pkgs.linuxPackages_latest if you want the non LTS kernel
  boot.kernelPackages = pkgs.linuxPackages;

  networking.hostName = "wither";
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Enable networking
  networking.networkmanager.enable = true;
  networking.enableIPv6 = false;

  # Bluetooth settings
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = false;
  hardware.bluetooth.settings.General.Experimental = true; #battery level of connected devices
  hardware.bluetooth.settings.General.FastConnectable = true;

  # Set your time zone.
  time.timeZone = "Europe/Vilnius";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Enables LY instead of sddm
  services.displayManager.ly =  {
    enable = true;
    settings = {
      numlock = true;
      animation = "matrix";
      bigclock = true;

    };
  };

  # Enable the KDE Plasma Desktop Environment.
  #services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us, lt";
    variant = "";
    options = "grp:win_space_toggle";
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
    # jack.enable = true;
  };

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  users.users."audxius" = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Aliases for bash
  programs.bash.shellAliases = {
    rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#wither";
    upgrade = "sudo nix flake update --flake /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos#wither";
    cleanup = "sudo nix-collect-garbage -d && nix-store --optimise";
  };

  stylix.enable = true;
  # You can find themes at https://tinted-theming.github.io/tinted-gallery/
  stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/tokyodark.yaml";

  programs.steam = {
    enable = true;
  };

  # Installed packages on the system
  environment.systemPackages = with pkgs; [
      neovim
      optnix
      nh
      zellij
      openssh_hpn
      kitty
      ripgrep
      fd
      zed-editor
      vscodium
      vscode
      discord
      nextcloud-client
      meld
      # For lazyvim to stop fucking complaining
      gcc
      tree-sitter
      gnumake

      nordvpn
      tailscale
      prismlauncher
  ];

  # /etc/nixos belongs to me, so editing it and "git" need no sudo
  system.activationScripts.etcNixosOwner = "chown -R audxius:users /etc/nixos";

  # settings for ssh
  services.openssh.enable = true;
  services.openssh.settings.PermitRootLogin = "no";
  programs.ssh.package = pkgs.openssh_hpn;

  # Tailscale
  services.tailscale.enable = true;
  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ config.services.tailscale.interfaceName ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };

  # NordVPN
  services.nordvpn.enable = true;
  services.nordvpn.group = "wheel";

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
