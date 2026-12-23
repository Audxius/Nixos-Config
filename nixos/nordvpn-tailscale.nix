{ config, pkgs, ... }:

let
  ts = config.services.tailscale;
in
{
  services.tailscale.enable = true;

  services.nordvpn = {
    enable = true;
    group = "wheel";
  };

  networking.nftables.enable = true;

  networking.firewall = {
    enable = true;
    trustedInterfaces = [ ts.interfaceName ];
    allowedUDPPorts = [ ts.port ];
  };

  systemd.services.tailscaled.serviceConfig.Environment = [
    "TS_DEBUG_FIREWALL_MODE=nftables"
  ];

  # While connected, NordVPN's firewall drops everything that isn't inside its
  # own tunnel, unless it carries NordVPN's mark (0xe1f1). Put that mark on
  # Tailscale traffic, and only on Tailscale traffic, so both can run at once.
  networking.nftables.tables.nordvpn-tailscale = {
    family = "inet";
    content = ''
      chain output {
        # Must run before NordVPN's output chain (priority mangle).
        type route hook output priority mangle - 10; policy accept;

        # tailscaled's own encrypted traffic: peers, relays, login server
        meta mark & 0x00ff0000 == 0x00080000 meta mark set 0x0000e1f1

        # Your traffic to machines on the tailnet
        oifname "${ts.interfaceName}" meta mark set 0x0000e1f1
      }

      chain input {
        # Must run before NordVPN's input chain (priority filter).
        type filter hook input priority filter - 10; policy accept;

        # Connections coming in from the tailnet
        iifname "${ts.interfaceName}" ct mark set 0x0000e1f1

        # Direct connections from other Tailscale machines
        udp dport ${toString ts.port} ct mark set 0x0000e1f1
      }
    '';
  };

  # Meshnet uses the same 100.64.0.0/10 addresses as Tailscale, so keep it off.
  # NordVPN stores this setting in its own state, not in a config file, so it
  # is applied each time the NordVPN daemon starts.
  systemd.services.nordvpn-meshnet-off = {
    description = "Turn off NordVPN Meshnet";
    wantedBy = [
      "multi-user.target"
      "nordvpnd.service"
    ];
    after = [ "nordvpnd.service" ];
    partOf = [ "nordvpnd.service" ];

    path = [
      config.services.nordvpn.package
      pkgs.gnugrep
    ];

    # The nordvpn command needs a writable home directory for its log.
    environment.HOME = "/run/nordvpn-meshnet-off";

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      RuntimeDirectory = "nordvpn-meshnet-off";
    };

    script = ''
      # The daemon can take a few seconds to answer after it starts.
      for _ in {1..30}; do
        if settings=$(nordvpn settings 2>&1); then
          if ! grep -q "Meshnet: enabled" <<< "$settings"; then
            echo "Meshnet is off"
            exit 0
          fi
          nordvpn set meshnet off || true
        fi
        sleep 1
      done
      echo "Could not turn Meshnet off: $settings" >&2
      exit 1
    '';
  };
}
