{ pkgs, ... }:
# Lets Tailscale work while the Mullvad app is connected.
#
# Mullvad's firewall drops everything that isn't going through its tunnel,
# including Tailscale (100.64.0.0/10, fd7a:115c:a1e0::/48). Marking Tailscale
# traffic with Mullvad's exclusion marks makes Mullvad let it through, so the
# homelab stays reachable over Tailscale while everything else goes via Mullvad.
#
# 100.64.0.0/24 is excluded: Mullvad's own in-tunnel DNS servers live there,
# and they must keep going through Mullvad.
#
# Keep Mullvad's DNS content blockers OFF (mullvad dns set default): with them on,
# Mullvad's resolver is 100.64.0.x, and Tailscale's own firewall drops replies from
# 100.64.0.0/10 that don't arrive on tailscale0 -> no DNS at all while connected.
# Without blockers it's 10.64.0.1, which is fine. (Zen blocks ads itself.)
#
# The marks are Mullvad's split-tunnel marks; if a Mullvad update changes them,
# Tailscale stops working while Mullvad is connected until they're updated here.
let
  ruleset = pkgs.writeText "mullvad-tailscale.nft" ''
    table inet mullvad-tailscale
    delete table inet mullvad-tailscale
    table inet mullvad-tailscale {
      chain outgoing {
        type route hook output priority -100; policy accept;
        ip daddr 100.64.0.0/10 ip daddr != 100.64.0.0/24 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
        ip6 daddr fd7a:115c:a1e0::/48 ct mark set 0x00000f41 meta mark set 0x6d6f6c65;
      }
      chain incoming {
        type filter hook input priority -100; policy accept;
        ip saddr 100.64.0.0/10 ip saddr != 100.64.0.0/24 ct mark set 0x00000f41;
        ip6 saddr fd7a:115c:a1e0::/48 ct mark set 0x00000f41;
      }
      # mullvad-exclude (split tunnelling, used by the "real me" Brave): Mullvad marks the
      # excluded app's packets 0x6d6f6c65 and its connections exactly 0xf41, then only
      # masquerades / lets replies in for ct mark == 0xf41. Tailscale's mangle rule copies
      # (packet mark & 0xff0000) into the ct mark, turning it into 0x6f0f41 -> no masquerade,
      # packets leave Wi-Fi with the tunnel's 10.x source and nothing comes back.
      # Runs after both mangle chains (-150) and before Mullvad's filter/nat: put it back.
      chain fix-split-tunnel {
        type filter hook output priority -140; policy accept;
        ct mark and 0x0000ffff == 0x00000f41 ct mark set 0x00000f41;
      }
    }
  '';
in
{
  systemd.services.mullvad-tailscale = {
    description = "Let Tailscale traffic and mullvad-exclude'd apps bypass the Mullvad tunnel";
    # a changed ruleset gets reloaded by nixos-rebuild switch
    restartTriggers = [ ruleset ];
    wantedBy = [ "multi-user.target" ];
    after = [ "network-pre.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.nftables}/bin/nft -f ${ruleset}";
      ExecStop = "${pkgs.nftables}/bin/nft delete table inet mullvad-tailscale";
    };
  };
}
