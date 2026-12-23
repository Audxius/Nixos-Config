{
  description = "Your new nix config";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Home Manager
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Zen Browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    # Plasma Manager
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # Stylix
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
      
  };

  outputs = { self, nixpkgs, home-manager, plasma-manager, stylix, ... } @ inputs: {
    nixosConfigurations = {
      wither = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};

        modules = [
          stylix.nixosModules.stylix
          ./nixos/configuration.nix
	  ./home-manager/nvidia.nix
          home-manager.nixosModules.home-manager
          {
	          home-manager.backupCommand = "rm -f";  
            home-manager.extraSpecialArgs = {inherit inputs;};
            home-manager.users.audxius = import ./home-manager/home.nix;
          }
        ];
      };
    };
  };
}

