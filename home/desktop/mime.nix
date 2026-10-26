{ lib, ... }:

let
  editor = "nvim-kitty.desktop";
  browser = "zen-beta.desktop";
  telegram = "org.telegram.desktop.desktop";
  textTypes = [
    "text/plain" "text/markdown" "text/x-python" "text/x-csrc" "text/x-chdr"
    "text/x-c++src" "text/x-c++hdr" "text/x-rust" "text/x-go" "text/x-java"
    "text/x-lua" "text/x-cmake" "text/x-log" "text/x-makefile" "text/css"
    "text/csv" "text/x-nix" "text/xml" "text/javascript" "text/x-readme"
    "application/xml" "application/json" "application/x-yaml" "application/toml"
    "application/javascript" "application/x-docbook+xml" "application/x-zerosize"
  ];
  browserTypes = [
    "text/html" "application/xhtml+xml" "application/x-extension-htm"
    "application/x-extension-html" "application/x-extension-shtml"
    "application/x-extension-xht" "application/x-extension-xhtml"
    "x-scheme-handler/http" "x-scheme-handler/https" "x-scheme-handler/chrome"
  ];
in
{
  # Declarative default apps, so Zed/VSCode can't quietly make themselves the default
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs textTypes (_: editor)
      // lib.genAttrs browserTypes (_: browser)
      // {
        "inode/directory" = "org.kde.dolphin.desktop";
        "x-scheme-handler/tg" = telegram;
        "x-scheme-handler/tonsite" = telegram;
        "x-scheme-handler/ton" = telegram;
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        "x-scheme-handler/discord-455712169795780630" = "discord-455712169795780630.desktop";
      };
  };
  # Replace the hand-edited file instead of failing the rebuild on it
  xdg.configFile."mimeapps.list".force = true;
}
