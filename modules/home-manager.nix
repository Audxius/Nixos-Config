# Wires home-manager into the system; audxius's own config lives in ../home.
{ inputs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    # Replace an existing *.backup instead of failing activation with
    # "… would be clobbered" (the recurring gtk/.backup failures).
    overwriteBackup = true;
    extraSpecialArgs = { inherit inputs; };
    users.audxius = import ../home;
  };
}
