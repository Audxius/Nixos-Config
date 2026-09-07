{ pkgs, inputs, ... }:

{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;
    profiles.default = {
      id = 0;
      isDefault = true;
      settings = {
        # without this, installed extensions sit disabled until you manually enable each one
        "extensions.autoDisableScopes" = 0;
        "zen.tabs.vertical.right-side" = true;
        "signon.rememberSignons" = false;    # stop offering to save passwords
        "signon.autofillForms" = false;      # stop autofilling from built-in manager
        "signon.generation.enabled" = false; # stop suggesting generated passwords
	"zen.theme.hide-unified-extensions-button" = false; # stops warning 
      };
      extensions.packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
        #ublock-origin
        sponsorblock
        bitwarden
        return-youtube-dislikes
        privacy-badger
        adnauseam
	remove-youtube-s-suggestions # RYS — hides suggestions, feed, comments, shorts
      ];

      search = {
        default = "ddg";
        force = true;
      };
    };
  };
}
