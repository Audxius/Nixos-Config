{ inputs, lib, config, pkgs, ... }:

{
  programs.zed-editor.enable = true;
  programs.vscodium.enable = true;

  stylix.targets = {
    zed.enable = true;
    vscodium.enable = true;
    vscode.enable = true;

    zen-browser = {
      enable = true;
      enableCss = true;
      profileNames = [ "audxius" ];
    };
  };
}
