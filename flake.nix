{
  description = "All my bs";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord.url = "github:FlameFlag/nixcord";
    # "command not found" says which package has it; `, <cmd>` runs it
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Noctalia 4: nixpkgs dropped it for v5, so it comes from the last
    # nixpkgs that had it (features/noctalia)
    nixpkgs-noctalia.url = "github:nixos/nixpkgs/02c087f3fe673c9e317f206a627cb6b910336dbe";
    photogimp = {
      url = "github:Diolinux/PhotoGIMP";
      flake = false;
    };
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      features = import ./features.nix;
      # every feature that's on in features.nix = its folder in ./features
      enabled = builtins.filter (f: features.${f}) (builtins.attrNames features);
    in {
      nixosConfigurations.wither = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs; };
        modules = [ ./configuration.nix ] ++ map (f: ./features/${f}) enabled;
      };
    };
}
