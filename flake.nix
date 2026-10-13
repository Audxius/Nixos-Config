{
  description = "All my bs";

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

    # Dots for caelestia shell.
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
      ++ optional features.hyprland      ./hyprland
      # caelestia is a Hyprland shell — skipped while hyprland is off.
      ++ optional (features.hyprland && features.caelestia) ./caelestia
      ++ optional features.communication ./communication
      ++ optional features.niri          ./niri
      ++ optional features.noctalia ./noctalia;
    };
  };
}
