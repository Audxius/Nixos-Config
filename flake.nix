{
  description = "A very basic flake";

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

    photogimp = {
      url = "github:Diolinux/PhotoGIMP";
      flake = false;
    };

    # Dots for caelestia shell.
    # Stays declared + locked even when the caelestia toggle is off: inputs are
    # fetched lazily, so if nothing references it, it is never downloaded/built.
    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, ... }@inputs:
  let
    # Feature toggles live in ./features.nix (flip with `snow toggle`).
    features = import ./features.nix;

    inherit (nixpkgs.lib) optional;
  in {
    packages.x86_64-linux.hello = nixpkgs.legacyPackages.x86_64-linux.hello;
    packages.x86_64-linux.default = self.packages.x86_64-linux.hello;

    nixosConfigurations.wither = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs features; };
      modules = [
        ./configuration.nix
      ]
      ++ optional features.caelestia     ./caelestia
      ++ optional features.communication ./communication;
    };
  };
}
