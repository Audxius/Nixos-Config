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
