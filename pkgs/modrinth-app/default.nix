# Modrinth App from upstream's prebuilt AppImage. nixpkgs' modrinth-app is partly unfree,
# so it's never in cache.nixos.org and builds from source (Rust + frontend) on every bump.
# Update: version + hash (nix store prefetch-file --name modrinth-app.AppImage <url>);
# latest version is in https://launcher-files.modrinth.com/updates.json
{ appimageTools, fetchurl }:

let
  pname = "modrinth-app";
  version = "0.23.3";
  src = fetchurl {
    url = "https://launcher-files.modrinth.com/versions/${version}/linux/Modrinth%20App_${version}_amd64.AppImage";
    name = "modrinth-app-${version}.AppImage";
    hash = "sha256-aWE2YUNyYyYr8vNMYB1tBvhhARueiCpnNsx9XPP6O2o=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # libs Minecraft (LWJGL) dlopens at runtime, which the AppImage doesn't ship
  extraPkgs = pkgs: with pkgs; [
    libGL glfw openal flite alsa-lib libpulseaudio pipewire udev
    xorg.libX11 xorg.libXcursor xorg.libXrandr xorg.libXxf86vm xorg.libXext xorg.xrandr
  ];

  extraInstallCommands = ''
    for f in ${contents}/*.desktop; do
      install -Dm444 "$f" "$out/share/applications/$(basename "$f")"
      substituteInPlace "$out/share/applications/$(basename "$f")" --replace-fail 'Exec=ModrinthApp' 'Exec=modrinth-app %u'
    done
    cp -r ${contents}/usr/share/icons $out/share/ 2>/dev/null || true
  '';

  meta.mainProgram = pname;
}
