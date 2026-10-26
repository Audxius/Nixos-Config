{ pkgs, ... }:

{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      package = pkgs.nerd-fonts.jetbrains-mono;
      size = 13;
    };

    themeFile = "Floraverse"; # or any theme from the kitty-themes collection

    settings = {
      background_opacity = "0.9"; # Aero glass already blurs behind it
      background_blur = 1;
      scrollback_lines = 10000;
      # Restoring the last (maximized) size made kitty open at niri's default
      # width and then jump to maximized; niri's window rules size it instead.
      remember_window_size = "no";
      enable_audio_bell = false;
      confirm_os_window_close = 0;
      shell = "${pkgs.zellij}/bin/zellij"; # boot straight into zellij
    };

    keybindings = {
      "ctrl+shift+t" = "new_tab_with_cwd";
    };
  };
}
