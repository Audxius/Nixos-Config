{ inputs, lib, config, pkgs, ... }: {
  # You can import other home-manager modules here
  imports = [
    # If you want to use home-manager modules from other flakes (such as nix-colors):
    # inputs.nix-colors.homeManagerModule

    # You can also split up your configuration and import pieces of it here:
    # ./nvim.nix
    ./zen.nix
    ./plasma.nix
    ./stylix.nix

  

    # So optnix would find every config
    ({ lib, options, ... }: {
      options.optnixOptions = lib.mkOption {
        type = lib.types.raw;
        internal = true;
        readOnly = true;
      };

      config.optnixOptions = options;
    })

  ];

  home = {
    username = "audxius";
    homeDirectory = "/home/audxius";
  };

  # Add stuff for your user as you see fit:
  # programs.neovim.enable = true;
  # home.packages = with pkgs; [ steam ];

  # Enable home-manager
  programs.home-manager.enable = true;
  
  # Git config
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Audxius";
        email = "audxius@protonmail.com";
      };
    };
  };

  programs.kitty = lib.mkForce {
  enable = true;
  settings = {
    confirm_os_window_close = 0;
    dynamic_background_opacity = true;
    enable_audio_bell = false;
    background_opacity = "0.5";
    background_blur = 5;
  };
};

  # Give optnix scope to reach everything
  xdg.configFile."optnix/config.toml".text = ''
  [scopes.nixos]
  description = "NixOS options"
  options-list-cmd = """
  nix eval /etc/nixos/nixos#nixosConfigurations.wither --json --apply 's: builtins.filter (v: v.visible && !v.internal) (s.pkgs.lib.optionAttrSetToDocList s.options)'
  """

  [scopes.home-manager]
  description = "Home Manager options"
  options-list-cmd = """
  nix eval /etc/nixos/nixos#nixosConfigurations.wither --json --apply 's: builtins.filter (v: v.visible && !v.internal) (s.pkgs.lib.optionAttrSetToDocList s.config.home-manager.users.audxius.optnixOptions)'
  """
  '';

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  home.stateVersion = "26.05";
}
