# The `snow` command (see ./snow.sh), with its tab completion.
{ writeShellApplication, symlinkJoin, runCommand, coreutils, findutils, gawk, gnugrep, gnused, git, nh }:

let
  snow = writeShellApplication {
    name = "snow";
    # git, nh and the text tools come with it; sudo, nixos-rebuild and nix come from the system
    runtimeInputs = [ coreutils findutils gawk gnugrep gnused git nh ];
    bashOptions = [ ];   # it checks exit codes itself (grep -q, failed rebuilds, ...)
    text = builtins.readFile ./snow.sh;
  };

  completion = runCommand "snow-completion" { } ''
    install -Dm644 ${./completion.bash} $out/share/bash-completion/completions/snow
  '';
in
symlinkJoin {
  name = "snow";
  paths = [ snow completion ];
  meta.mainProgram = "snow";
}
