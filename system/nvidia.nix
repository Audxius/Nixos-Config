{ config, lib, pkgs, ... }:

{
  # Intel iGPU drives the desktop, the RTX 3050 sleeps until something needs it.
  # Bus IDs from lspci: 0000:00:02.0 (Intel) and 0000:01:00.0 (NVIDIA).
  services.xserver.videoDrivers = [ "nvidia" ];   # also what loads the driver on Wayland

  hardware.graphics.enable = true;   # steam already turns on enable32Bit

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;   # dGPU powers fully down when idle
    open = false;                         # proprietary module; `true` also works on Ampere
    nvidiaSettings = false;               # GUI tool, not needed on Wayland-only
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;    # provides the `nvidia-offload` wrapper
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  # The NVIDIA Vulkan driver crashes the Godot editor, and Godot prefers the
  # discrete GPU, so hide the NVIDIA ICD from it (it renders on Intel instead).
  # The .desktop entry calls the store path directly, so it is rewritten too.
  nixpkgs.overlays = [
    (final: prev: {
      godot = prev.symlinkJoin {
        name = "godot-intel-vulkan";
        paths = [ prev.godot ] ++ prev.lib.optional (prev.godot ? man) prev.godot.man;
        nativeBuildInputs = [ prev.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/godot --set VK_LOADER_DRIVERS_DISABLE '*nvidia*'
          for f in $out/share/applications/*.desktop; do
            target=$(readlink -f "$f"); rm "$f"
            sed "s|${prev.godot}/bin/godot|$out/bin/godot|g" "$target" > "$f"
          done
        '';
        # symlinkJoin only has an `out` output; godot's meta asks for "out" + "man"
        meta = prev.godot.meta // { outputsToInstall = [ "out" ]; };
      };
    })
  ];
}
