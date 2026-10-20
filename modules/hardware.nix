# Bluetooth, controllers, sound and printing.
{ pkgs, ... }:

{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;      # shows battery charge of connected devices
        FastConnectable = true;   # faster connects, slightly more power
      };
      Policy.AutoEnable = true;   # enable adapters as soon as they appear
    };
  };

  # Xbox controllers over Bluetooth: driver + let the logged-in user read them
  hardware.xpadneo.enable = true;
  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "xbox-bt-evdev-uaccess";
      destination = "/lib/udev/rules.d/70-xbox-bt-evdev-uaccess.rules";
      text = ''
        SUBSYSTEM=="input", KERNEL=="event*", ATTRS{id/bustype}=="0005", ATTRS{id/vendor}=="045e", TAG+="uaccess"
      '';
    })
  ];

  # Sound: PipeWire with PulseAudio/ALSA compatibility
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.printing.enable = true;
}
