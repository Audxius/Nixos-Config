# User accounts and their login shell.
{ pkgs, ... }:

{
  users.users.audxius = {
    isNormalUser = true;
    description = "audxius";
    extraGroups = [ "networkmanager" "wheel" "ydotool" ];
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;      # registers zsh in /etc/shells
  programs.ydotool.enable = true;  # input automation (the ydotool group above)
}
