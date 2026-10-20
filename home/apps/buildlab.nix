# `buildlab`: Peplink's firmware build container (gerrit: pepos/build/buildlab),
# run the way the FusionWifi wiki describes ("Build pepos image with buildlab").
#
#   mkdir fw && cd fw && buildlab     first run in an empty folder: checks out
#                                     pepos/build/firmware there, opens a shell
#   buildlab                          later: a shell in the container, in this folder
#   buildlab make -j6 all.d           run a command in it directly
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

      # USE_FAKEROOT=0: the LT team's way; otherwise fakeroot needs ptrace
      # opened up for the whole laptop (kernel.yama.ptrace_scope = 0)
      exec docker run --rm -i "''${tty[@]}" --privileged \
        -v "$lab:/home/user" \
        -v "$PWD:/home/user/build" \
        -v /etc/localtime:/etc/localtime:ro \
        -v "$SSH_AUTH_SOCK:/import/sock" \
        -e LAB_ID="$(id -u):$(id -g)" \
        -e LAB_EMAIL=audrius.barauskis@peplink.com \
        -e USE_FAKEROOT=0 \
        docker-registry.peplink.com/buildlab:latest "$@"
    '';
  };
in
{
  home.packages = [ buildlab ];
}
