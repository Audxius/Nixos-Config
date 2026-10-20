{ inputs, ... }:

{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  # Switched from Vencord to Equicord: it's a Vencord fork with every Vencord
  # plugin plus extras. Most of the plugins below are Equicord-only, and
  # nixcord refuses to build if an Equicord-only plugin is enabled with
  # Vencord as the client. vencord.enable and equicord.enable are mutually
  # exclusive, so only equicord is set here.
  programs.nixcord = {
    enable = true;
    discord.equicord.enable = true;

    config = {
      frameless = true;
      plugins = {
        gameActivityToggle.enable = true;
        typingIndicator.enable = true;

        # "betterVolume" -> volumeBooster (raise user/stream volume past max)
        volumeBooster.enable = true;

        # "splitLargeMessages" (Equicord-only)
        splitLargeMessages.enable = true;

        # "imageUtilities" was a BetterDiscord plugin; closest equivalents:
        imageZoom.enable = true;           # zoom into images/gifs (also covers "betterImageViewer")
        reverseImageSearch.enable = true;  # image search in context menu
        imageFilename.enable = true;       # filename tooltip on hover

        # "uncompressedImages" -> fixImagesQuality (load original resolution)
        fixImagesQuality.enable = true;

        # "doNotTrack" is built into the client core now, no plugin to enable.
        # clearUrls is the closest togglable thing (strips trackers from URLs you send):
        clearUrls.enable = true;

        # "writeUppercase" -> writeUpperCase (Equicord-only)
        writeUpperCase.enable = true;

        # "betterSearchPage" was a BetterDiscord plugin; closest equivalents:
        searchFix.enable = true;          # fixes the broken search error (Equicord-only)
        fullSearchContext.enable = true;  # full context menu in search results

        # "gifCaptioner" -> gifMaker (create/caption GIFs, Equicord-only)
        gifMaker.enable = true;

        # "pingNotification" -> pingNotifications (Equicord-only)
        pingNotifications.enable = true;

        # "autoScroll": no exact plugin exists; middleClickTweaks is the closest (Equicord-only)
        middleClickTweaks.enable = true;

        # "moreQuickReacts" -> moreQuickReactions
        moreQuickReactions.enable = true;

        # "autoTranslate" -> translate plugin with autoTranslate off
        translate = {
          enable = true;
          autoTranslate = false;
        };

        # "jumptToTop" -> jumpTo (jump to start/bottom of channel, Equicord-only)
        jumpTo.enable = true;

        hideMedia.enable = true;

        # "hideDisabledEmoji": no Vencord/Equicord equivalent exists (was a
        # BetterDiscord plugin). fakeNitro is the opposite approach — it lets
        # you USE those emojis instead of hiding them — enable if you want:
        # fakeNitro.enable = true;
      };
    };
  };
}
