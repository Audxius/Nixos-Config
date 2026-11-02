{ pkgs, inputs, ... }:

{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;

    # AdNauseam (uBO fork) reads managed storage from policies.json.
    # toOverwrite.filterLists REPLACES the enabled set on every launch, so the
    # defaults are listed too — toggling lists in the dashboard won't stick.
    policies."3rdparty".Extensions."adnauseam@rednoise.org".toOverwrite.filterLists = [
      # AdNauseam defaults
      "adnauseam-filters"
      "eff-dnt-whitelist"
      "ublock-filters"
      "ublock-badware"
      "ublock-privacy"
      "ublock-unbreak"
      "ublock-quick-fixes"
      "easylist"
      "easyprivacy"
      "urlhaus-1"
      # annoyances — login nags (reddit "join" modal), popups, cookie banners, app banners
      "ublock-annoyances"
      "easylist-annoyances"
      "adguard-other-annoyances"
      "adguard-popup-overlays"
      "adguard-mobile-app-banners"
      "ublock-cookies-easylist"
      "fanboy-cookiemonster"
    ];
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

      # Which extension buttons sit where in the toolbar.
      # nav-bar = the visible toolbar; unified-extensions-area = behind the puzzle-piece menu.
      # Order within each list is left-to-right. Move an id between lists to re-pin.
      extensionButtons = {
        "nav-bar" = [
          "{446900e4-71c2-419f-a6a7-df9c091e268b}" # bitwarden
        ];
        "unified-extensions-area" = [
          "sponsorBlocker@ajay.app"     # sponsorblock
          "jid1-MnnxcxisBPnSXQ@jetpack" # privacy badger
          "adnauseam@rednoise.org"      # adnauseam
          "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" # return youtube dislike
          "{21f1ba12-47e1-4a9b-ad4e-3a0260bbeb26}" # RYS (remove youtube suggestions)
        ];
      };

      search = {
        default = "ddg";
        force = true;
      };
    };
  };
}
