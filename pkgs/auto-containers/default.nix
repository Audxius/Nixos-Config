# Auto Containers (https://addons.mozilla.org/firefox/addon/auto-containers/), patched.
# Not in the rycee firefox-addons set. Update: bump version, url and sha256 together
# (https://addons.mozilla.org/api/v5/addons/addon/auto-containers/ -> current_version.file);
# if respect-containers.patch no longer applies the build fails loudly instead of skipping it.
#
# respect-containers.patch (background.js):
#   - containers you pick by hand are respected: upstream moves every tab whose domain has
#     no rule out of a named container into a fresh tmp_N one (even a blank tab opened
#     straight into a container), which breaks logins. Now a tab in a hand-picked container
#     (one no rule names) stays there unless a rule says otherwise. Containers that rules use
#     (e.g. "YouTube") still push other sites out to tmp_N, so logged-in accounts stay alone.
#   - no close+reopen on the first page of a new tab: a blank Default-container tab moves to
#     a fresh tmp_N container as soon as it opens, and keeps it when you search/type a URL.
#     (Needs zen.urlbar.replace-newtab = false, else Zen only creates the tab on Enter.)
# Unchanged: tmp_N containers split per domain, rules move tabs to their container.
# Repacking drops Mozilla's signature; the profile already allows unsigned add-ons.
{ pkgs }:

let
  addonId = "@auto-containers.shajirr";
  version = "2026.9.12";
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "auto-containers";
  inherit version;
  src = pkgs.fetchurl {
    url = "https://addons.mozilla.org/firefox/downloads/file/5025407/auto_containers-${version}.xpi";
    sha256 = "879b370ccc499e395bb648f91a48bad6c5c2a3afea099bd80505319a751639d1";
  };
  nativeBuildInputs = [ pkgs.unzip pkgs.zip ];
  passthru = { inherit addonId; };

  unpackPhase = ''
    unzip -q $src -d src
    cd src
    rm -rf META-INF
  '';

  patches = [ ./respect-containers.patch ];
  # bump the add-on's own version (store files all share one mtime) so Zen reloads the
  # patched copy instead of keeping its cached one; raise the last number when the patch changes
  postPatch = ''
    substituteInPlace manifest.json --replace-fail '"version": "${version}"' '"version": "${version}.4"'
  '';

  installPhase = ''
    dst=$out/share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}
    mkdir -p "$dst"
    zip -q -X -r "$dst/${addonId}.xpi" .
  '';
}
