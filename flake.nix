{
  description = "All my bs";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    # To have home manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # For theming KDE plasma
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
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
    # For customizing nixcord
    nixcord.url = "github:FlameFlag/nixcord";
    # Prebuilt weekly nix-index database: "command not found" says which
    # package has it, and `, <cmd>` runs it without installing
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Windows 7 Aero look for Plasma (AeroThemePlasma), see system/aero.nix
    aerothemeplasma-nix = {
      url = "github:nyakase/aerothemeplasma-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # To install photoshop like visual and shortcuts to gimp
    photogimp = {
      url = "github:Diolinux/PhotoGIMP";
      flake = false;
    };
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      features = import ./features.nix;
      inherit (nixpkgs.lib) optional;
    in {
      nixosConfigurations.wither = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs features; };
        modules = [ ./configuration.nix ]
          ++ optional features.niri ./features/niri
          ++ optional features.noctalia ./features/noctalia
          ++ optional features.communication ./features/communication;
      };
    };
}
