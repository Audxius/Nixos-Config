# `buildlab`: Peplink's firmware build container (gerrit: pepos/build/buildlab),
# started like the firmware repo's own compose.mono.yml does (the FusionWifi
# wiki page "Build pepos image with buildlab" is older than that).
#
#   mkdir fw && cd fw && buildlab     first run in an empty folder: checks out
#                                     pepos/build/firmware there, opens a shell
#   buildlab                          later: a shell in the container, in this folder
#   buildlab make -j12 all.d V=0      run a command in it directly (its exit
#                                     status is passed on, so && works)
#   buildlab help                     the container's own help
#
# The folder you run it in is the build folder; ~/buildlab/lab-home is the
# container's home (shell history, .cvspass, ...). Docker comes from
# ../../system/work.nix. Update the image with:
#   docker pull docker-registry.peplink.com/buildlab:latest
{ pkgs, ... }:

let
  buildlab = pkgs.writeShellApplication {
    name = "buildlab";
    runtimeInputs = [ pkgs.openssh ];
    text = ''
      lab="$HOME/buildlab/lab-home"
      mkdir -p "$lab/.ssh"

      # Work git identity inside the container (a real file: the container
      # can't follow links into the nix store)
      cat > "$lab/.gitconfig" <<'EOF'
      [user]
        name = Audrius Barauskis
        email = audrius.barauskis@peplink.com
      EOF

      # The signing server (keyservice) got new host keys on 2026-09-08 (buildlab
      # commit 52a1d4d), after the current image (v18.0) was built, so its
      # /etc/ssh/ssh_known_hosts still has the old one and signing fails with
      # "host key mismatch". known_hosts2 is also read by ssh, and a matching
      # key there wins. Remove when `docker inspect` shows an image newer than
      # 2026-09-08.
      cat > "$lab/.ssh/known_hosts2" <<'EOF'
      keyservice.pepos.peplink.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDIWOU/IifwC8BOcMJFpvk3bp0LvdRXqHEn646fbzTz5VX1SPiHXvRqTuPjyZCndPIp9pKgVdrjIYi3jYTnIAtN6WEPHNGCDiBWP9pjc2DrzRCT7Dhb1k9so2Qljxa7tikfpf5PyTPgaHT1SswrAaMIIYa154YLbkLf8D0Hqp9WLZ5FemV/M1upatKiZcelG0XJu3qRnsbtj6+MjtG4JpoqlMTODpZMwAp6fJ/Y/Ze/2wlEoqyVaRfVHqXZ9e2TkM6ExvuxZtGVXICtukENPRSC3Iwml0mMpKDznjGCVOAwCHQ8vGAM+DrrQN0s2MNN2tjX2HRp7on7jDSWMKr+ebPgfUNQvFcLl9x1vEyB1EB2mKs2RnGxWHwuGpupVLcSveEXfk1jAwNUdR08QMpXj/6JmnEIFbOTCRkjpgPnAkqOFrSVEtysxqdV22ylxrx4A/GgoqElvidFsToC4WFun3tDNUxphoFQ4URvVln/jTXMfq16DgVk+eYDvazKjY/UNm8=
      keyservice.pepos.peplink.com ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBP6b+2zVOnoEUvQufSlSSSzBQihmTeEuwJJx2kElDp9o5X4oipi+SnKyqIwhFgZeZ5acfQQBW8JhV9KHJGJ/WkI=
      keyservice.pepos.peplink.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFBglG7I54+Dcq9Fyrf2DPYR8nFtYwHNfCSYFVmGYHdS
      EOF

      # Gerrit is reached with the work key through the SSH agent; it has a
      # passphrase, so unlock it in the agent once if it isn't already
      key="$HOME/.ssh/work/new_id_ed25519"
      ssh-add -T "$key.pub" 2>/dev/null || ssh-add "$key"

      tty=()
      [ -t 0 ] && tty=(-t)

      # Same settings as the firmware repo's compose.yml, except the user: there it
      # is $USER, but it has to be the Gerrit name, which the container takes
      # from LAB_EMAIL by default
      exec docker run --rm -i "''${tty[@]}" --privileged \
        -v "$lab:/home/user" \
        -v "$PWD:/build" \
        -v /etc/localtime:/etc/localtime:ro \
        -v "$SSH_AUTH_SOCK:/import/sock" \
        -e LAB_ID="$(id -u):$(id -g)" \
        -e LAB_EMAIL=audrius.barauskis@peplink.com \
        -e LAB_GROUP=buildlab \
        -e LAB_BUILD_DIR=/build \
        -e LAB_RET_STATUS=y \
        docker-registry.peplink.com/buildlab:latest "$@"
    '';
  };
in
{
  home.packages = [ buildlab ];
}
