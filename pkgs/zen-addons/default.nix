# Self-written Zen/Firefox add-ons (also published on addons.mozilla.org, see LISTING.md).
# Each add-on = its own folder + the shared files it needs (same assembly as ./build.sh),
# packaged the way home-manager's programs.zen-browser.profiles.<p>.extensions.packages expects:
#   $out/share/mozilla/extensions/{ec8030f7-...}/<addonId>.xpi  +  passthru.addonId
# Locally built copies are unsigned, so the profile needs "xpinstall.signatures.required" = false.
{ pkgs }:
let
  common = [ "settings.js" "schema-base.js" "ui.css" "ui.js" "options.html" "options.js" "popup.html" "popup.js" ];
  focus = [ "blocked.html" "blocked.css" "blocked.js" ];
  theme = [ "palettes.js" "effects.css" "theme-content.js" "JetBrainsMono.woff2" "JetBrainsMono-Italic.woff2" "JetBrainsMono-OFL.txt" ];

  mkAddon = { dir, kind }:
    let
      src = ./. + "/${dir}";
      manifest = builtins.fromJSON (builtins.readFile "${src}/manifest.json");
      addonId = manifest.browser_specific_settings.gecko.id;
      shared = map (f: "${./shared}/${f}") (
        if kind == "plain" then [ ] else common ++ (if kind == "focus" then focus else theme));
    in pkgs.runCommand "${dir}-${manifest.version}" {
      nativeBuildInputs = [ pkgs.zip ];
      passthru = { inherit addonId; };
    } ''
      mkdir stage && cd stage
      cp -r ${src}/. .
      ${pkgs.lib.optionalString (shared != [ ]) "cp ${toString shared} ."}
      cp ${./LICENSE} LICENSE
      chmod -R u+w .
      rm -f icons/*.svg
      dst=$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}
      mkdir -p "$dst"
      zip -q -X -r "$dst/${addonId}.xpi" .
    '';
in {
  thread-only  = mkAddon { dir = "thread-only";  kind = "focus"; };  # Reddit: threads + about/wiki only
  subs-only    = mkAddon { dir = "subs-only";    kind = "focus"; };  # YouTube: subscriptions only
  neon-reddit  = mkAddon { dir = "neon-reddit";  kind = "theme"; };  # Reddit terminal theme
  neon-youtube = mkAddon { dir = "neon-youtube"; kind = "theme"; };  # YouTube terminal theme
  container-ips = mkAddon { dir = "container-ips"; kind = "plain"; }; # per-container Mullvad exit IPs
}
