{ inputs, lib, config, pkgs, ... }: {

  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  programs.zen-browser = {

    enable = true;

    profiles.audxius = {
      isDefault = true;
      search.default = "ddg";
      extensions.force = true;
      settings."zen.tabs.vertical.right-side" = true;
      settings.signon.rememberSignons = false; # stops offering to save passwords
      settings.signon.autofillForms = false; # stops auto filling from default password manager
      settings.signon.generation.enabled = false; #stops suggesting auto generated passwords
    };
    
    policies.ExtensionSettings = {
      "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
        default_area = "navbar";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "adnauseam@rednoise.org" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/adnauseam/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "jid1-MnnxcxisBPnSXQ@jetpack" = {
        default_area = "menupanel";
        install_url = "https://www.eff.org/files/privacy-badger-latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "{d867162c-4c38-4c5f-aca4-db6a6592d7da}" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/youtube-tweaks/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };

      # Extensions made by me
      "subs-only@audxius" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/subs-only-youtube-focus-mode/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "neon-terminal-reddit@audxius" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/neon-terminal-for-reddit/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "neon-terminal-youtube@audxius" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/neon-terminal-for-youtube/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "thread-only@audxius" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/thread-only-reddit-focus-mode/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
      "quiettok@browser-tools.local" = {
        default_area = "menupanel";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/quiettok-better-webview/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      };
    };
  };
}
