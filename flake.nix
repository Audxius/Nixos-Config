{
  description = "NixOS config for wither (audxius)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    
    # To have zen-browser
    zen-browser = {
    	url = "github:0xc000022070/zen-browser-flake";
    	inputs.nixpkgs.follows = "nixpkgs";
    	inputs.home-manager.follows = "home-manager";
    };
    
    # For theming zen browser with extensions n shit
    firefox-addons = {
    	url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
    	inputs.nixpkgs.follows = "nixpkgs";
    };

    # For theming KDE plasma
    plasma-manager = {
	    url = "github:nix-community/plasma-manager";
	    inputs.nixpkgs.follows = "nixpkgs";
	    inputs.home-manager.follows = "home-manager";
    };
    
    # For customizing nixcord
    nixcord = {
      url = "github:FlameFlag/nixcord";
    };

    # To have home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # To install photoshop like visual and shortcuts to gimp
    photogimp = {
      url = "github:Diolinux/PhotoGIMP";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, ... }@inputs:
  let
    # Feature toggles live in ./features.nix (flip with `snow toggle`).
    features = import ./features.nix;

    inherit (nixpkgs.lib) optional;
  in {
    nixosConfigurations.wither = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs features; };
      modules = [
        ./hosts/wither
      ]
      ++ optional features.hyprland      ./features/hyprland
      ++ optional features.communication ./features/communication
      ++ optional features.niri          ./features/niri
      ++ optional features.noctalia ./features/noctalia;
    };
  };
}
