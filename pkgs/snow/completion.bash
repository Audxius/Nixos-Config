# Tab completion for snow (bash; zsh loads it through bashcompinit).
_snow() {
  local cur=${COMP_WORDS[COMP_CWORD]} flake=${SNOW_FLAKE:-/etc/nixos}
  if [ "$COMP_CWORD" -eq 1 ]; then
    COMPREPLY=( $(compgen -W "-S -R -Ss -Syu rebuild edit toggle features battery --help status log push pull diff add commit" -- "$cur") )
  elif [ "${COMP_WORDS[1]}" = edit ] && [ "$COMP_CWORD" -eq 2 ]; then
    # every config file, as a path and as a bare name
    local files
    files=$(git -C "$flake" ls-files --cached --others --exclude-standard 2>/dev/null | grep -vE '^(flake\.lock|wallpapers/)')
    COMPREPLY=( $(compgen -W "$files $(printf '%s\n' $files | sed 's#.*/##')" -- "$cur") )
  elif [ "${COMP_WORDS[1]}" = battery ] && [ "$COMP_CWORD" -eq 2 ]; then
    COMPREPLY=( $(compgen -W "full save" -- "$cur") )
  elif [ "${COMP_WORDS[1]}" = toggle ]; then
    if [ "$COMP_CWORD" -eq 2 ]; then
      COMPREPLY=( $(compgen -W "$(sed -nE 's/^  ([A-Za-z0-9_-]+) = (true|false);.*/\1/p' "$flake/features.nix" 2>/dev/null)" -- "$cur") )
    elif [ "$COMP_CWORD" -eq 3 ]; then
      COMPREPLY=( $(compgen -W "on off" -- "$cur") )
    fi
  fi
}
complete -F _snow snow
