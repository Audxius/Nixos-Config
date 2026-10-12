{ lib, pkgs, ... }:

let
  # Godot's Wayland windows use these app-ids, but nixpkgs only ships
  # org.godotengine.Godot4.x.desktop, so docks can't match them to an icon.
  # Hidden entries named after the app-ids fix that.
  hidden = name: {
    inherit name;
    exec = "godot %f";
    icon = "godot";
    noDisplay = true;
  };

  # Same launcher, but with --maximized so it opens full size straight away
  # (Godot ignores niri's open-maximized window rule). ~/.local/share wins
  # over the package's copy.
  desktopName = "org.godotengine.Godot${lib.versions.majorMinor pkgs.godot.version}.desktop";
  maximizedDesktop = pkgs.runCommand desktopName { } ''
    sed 's|^Exec=\(\S*\)|Exec=\1 --maximized|' \
      ${pkgs.godot}/share/applications/${desktopName} > $out
  '';
in
{
  home.packages = [ pkgs.godot ];

  xdg.desktopEntries = {
    "org.godotengine.ProjectManager" = hidden "Godot Project Manager";
    "org.godotengine.Editor" = hidden "Godot Engine";
  };

  xdg.dataFile."applications/${desktopName}".source = maximizedDesktop;
}
