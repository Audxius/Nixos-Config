{ pkgs, ... }:
let
  user = "audxius";

  iptables  = "${pkgs.iptables}/bin/iptables";
  ip6tables = "${pkgs.iptables}/bin/ip6tables";
  wg        = "${pkgs.wireguard-tools}/bin/wg";

  # Reject anything not leaving via the tunnel, except WireGuard's own
  # encrypted packets (marked with wg's fwmark) and local destinations.
  killRule = action: cmd:
    "${cmd} ${action} OUTPUT ! -o wg0 -m mark ! --mark $(${wg} show wg0 fwmark) -m addrtype ! --dst-type LOCAL -j REJECT";
in
{
  networking.wg-quick.interfaces.wg0 = {
    autostart = false;
    address = [ "10.75.207.94/32,fc00:bbbb:bbbb:bb01::c:cf5d/128" ];  
    dns = [ "100.64.0.7" ];                     # [Interface] DNS (optional)
    privateKeyFile = "/etc/wireguard/wg0.key";
    peers = [{
      publicKey = "nJEWae9GebEY7yJONXQ1j4gbURV4QULjx388woAlbDs=";       # [Peer] PublicKey
      endpoint = "45.134.212.79:51820";     # [Peer] Endpoint
      allowedIPs = [ "0.0.0.0/0" "::/0" ];    # [Peer] AllowedIPs
      persistentKeepalive = 25;
    }];

    # Kill switch: active only while the tunnel is up.
    postUp = ''
      ${killRule "-I" iptables}
      ${killRule "-I" ip6tables}
    '';
    preDown = ''
      ${killRule "-D" iptables}
      ${killRule "-D" ip6tables}
    '';
  };

  # Strict reverse-path filtering drops replies on full-tunnel wg-quick setups
  networking.firewall.checkReversePath = "loose";

  # Let the user start/stop just this unit without a password prompt
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "wg-quick-wg0.service" &&
          subject.user == "${user}") {
        var verb = action.lookup("verb");
        if (verb == "start" || verb == "stop" || verb == "restart")
          return polkit.Result.YES;
      }
    });
  '';
}
