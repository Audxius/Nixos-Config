# Discord with Equicord (a Vencord fork with extra plugins)
{ inputs, ... }:

{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  programs.nixcord = {
    enable = true;
    discord.equicord.enable = true;

    config = {
      frameless = true;
      plugins = {
        gameActivityToggle.enable = true;
        typingIndicator.enable = true;
        volumeBooster.enable = true;
        splitLargeMessages.enable = true;
        imageZoom.enable = true;
        reverseImageSearch.enable = true;
        imageFilename.enable = true;
        fixImagesQuality.enable = true;
        clearUrls.enable = true;
        writeUpperCase.enable = true;
        searchFix.enable = true;
        fullSearchContext.enable = true;
        gifMaker.enable = true;
        pingNotifications.enable = true;
        middleClickTweaks.enable = true;
        moreQuickReactions.enable = true;
        translate = { enable = true; autoTranslate = false; };
        jumpTo.enable = true;
        hideMedia.enable = true;
      };
    };
  };
}
