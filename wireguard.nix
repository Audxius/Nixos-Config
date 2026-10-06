{ ... }:
let
  user = "audxius"; # your login name
in
{
  networking.wg-quick.interfaces.wg0 = {
    autostart = false;
    address = [ "10.x.x.x/32" ];              # [Interface] Address
    dns = [ "10.x.x.1" ];                     # [Interface] DNS (optional)
    privateKeyFile = "/etc/wireguard/wg0.key";
    peers = [{
      publicKey = "SERVER_PUBLIC_KEY=";       # [Peer] PublicKey
      # presharedKeyFile = "/etc/wireguard/wg0.psk";  # if your conf has one
      endpoint = "vpn.example.com:51820";     # [Peer] Endpoint
      allowedIPs = [ "0.0.0.0/0" "::/0" ];    # [Peer] AllowedIPs
      persistentKeepalive = 25;
    }];
  };

  # Let your user start/stop just this unit without a password prompt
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
