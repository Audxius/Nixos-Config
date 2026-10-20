{ ... }:

{
  programs.fastfetch = {
    enable = true;

    settings = {
      logo = {
        source = "nixos2"; # different NixOS ascii variant
        padding.right = 2;
      };

      display.separator = " → ";

      modules = [
        "title"
        "separator"
        "os"
        "host"
        "kernel"
        "uptime"
        "packages"
        "shell"
        "de"
        "wm"
        "terminal"
        {
          type = "cpu";
          format = "{name} ({cores-logical} cores)";
        }
        "gpu"
        "memory"
        "swap"
        "disk"
        "localip"
        "battery"
      ];
    };
  };
}
