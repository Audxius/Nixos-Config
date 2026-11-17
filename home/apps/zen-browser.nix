# Zen browser, hardened: the "alias" browser. Everything in my own name lives in Brave instead
# (home/packages.nix, brave-real-me), which runs outside the VPN.
#
# To reuse on another machine / account, copy:
#   home/apps/zen-browser.nix     this file (prefs, policies, extensions, fingerprinting)
#   pkgs/zen-addons/              own add-ons: container-ips (per-container Mullvad IPs),
#                                 neon themes (bundle their font), subs-only, thread-only
#   pkgs/auto-containers/         Auto Containers from AMO + respect-containers.patch
#   flake inputs                  zen-browser (0xc000022070/zen-browser-flake) and
#                                 firefox-addons (rycee); home-manager with inputs in specialArgs
# and, for the network side:
#   system/mullvad-tailscale.nix  only if Tailscale runs too: lets Tailscale and mullvad-exclude
#                                 (Brave) work while Mullvad is connected
#   services.mullvad-vpn.enable = true;
#   Mullvad app, set by hand:     lockdown mode on, auto-connect on, DNS content blockers OFF
#                                 (with Tailscale they break DNS, see mullvad-tailscale.nix)
# In Zen, once: Auto Containers' options -> Rules, one line per logged-in account container,
#   e.g. "*.youtube.com , YouTube". Containers no rule names are "picked by hand" and sticky.
{ pkgs, inputs, ... }:

let
  # self-written add-ons: pkgs/zen-addons/ (edit there, rebuild, restart Zen; ./build.sh for AMO zips)
  zenAddons = import ../../pkgs/zen-addons { inherit pkgs; };
  # Auto Containers from AMO, patched to respect containers you pick (see the file)
  auto-containers = import ../../pkgs/auto-containers { inherit pkgs; };
in
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;

    # AdNauseam (uBO fork) reads managed storage from policies.json.
    # toOverwrite.filterLists REPLACES the enabled set on every launch, so the
    # defaults are listed too — toggling lists in the dashboard won't stick.
    # AdNauseam applies the policy cached from the PREVIOUS launch, so after a
    # rebuild that changes this, restart Zen twice.
    policies."3rdparty".Extensions."adnauseam@rednoise.org".toOverwrite.filters = [
      # reddit logged-out "Join the most real place on the internet" popup + its scroll lock
      "www.reddit.com###desktop-dynamic-upsell-dialog"
      "www.reddit.com##html:style(overflow: auto !important;)"
      "www.reddit.com##body:style(overflow: auto !important;)"
    ];
    policies."3rdparty".Extensions."adnauseam@rednoise.org".toOverwrite.filterLists = [
      "user-filters" # required, or toOverwrite.filters above is never applied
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
    # youtube may autoplay with sound (direct links / new tabs); every other site keeps
    # the default "only after you interact" behaviour.
    policies.Permissions.Autoplay.Allow = [ "https://www.youtube.com" "https://youtube.com" ];

    # ---- privacy: no phoning home to Mozilla ----
    policies.DisableTelemetry = true;
    policies.DisableFirefoxStudies = true;
    policies.DisablePocket = true;
    policies.DisableFeedbackCommands = true;
    # DNS goes through Mullvad's in-tunnel resolver (and Tailscale MagicDNS); browser DoH
    # would send every lookup to Cloudflare instead and bypass both.
    policies.DNSOverHTTPS = { Enabled = false; Locked = true; };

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
        # our own add-ons (zenAddons below) are unsigned local builds; Zen honours this (Mozilla release builds don't)
        "xpinstall.signatures.required" = false;
        # no "Pop out this video" picture-in-picture button over videos
        "media.videocontrols.picture-in-picture.video-toggle.enabled" = false;

        # ===== Privacy & security hardening (arkenfox-style, "balanced") =====
        # Deliberately NOT here: resistFingerprinting itself (forced light mode, letterboxing),
        # clearing data on shutdown, permanent private browsing (it disables containers).

        # -- containers: Auto Containers puts each site in its own (temporary) container,
        #    container-ips gives each container its own Mullvad exit IP
        "privacy.userContext.enabled" = true;
        "privacy.userContext.ui.enabled" = true;
        # Ctrl+T opens a real blank tab (instead of the floating bar that creates the tab only
        # on Enter) so Auto Containers can give it its own container before you type; then a
        # search loads in place instead of the tab being closed and reopened
        "zen.urlbar.replace-newtab" = false;

        # -- tracking protection: strict = Total Cookie Protection (per-site cookie jars),
        #    known fingerprinters/cryptominers/social trackers blocked, URL tracking params stripped
        "browser.contentblocking.category" = "strict";
        "privacy.fingerprintingProtection" = true; # randomises canvas etc. without RFP's breakage
        # Turn on (nearly) every resistFingerprinting protection individually, minus the ones that
        # break things you want. Sites then see generic screen/window size, CPU tier, GPU name,
        # media devices, voices, keyboard layout, colour/contrast/motion settings, user agent,
        # installed fonts (pages only see a standard base set; the neon themes bundle their own)…
        # instead of values that link your containers together. Pages also see the clock as UTC
        # (what Tor/Mullvad Browser report too), not Vilnius time that mismatches the VPN country.
        # Left out on purpose:
        #   CSSPrefersColorScheme  sites keep dark mode
        #   Canvas*Prompt/Blocked  canvas is randomised instead (prompts/blocking break captchas)
        #   RoundWindowSize, SiteSpecificZoom, JSLocalePrompt   window sizing, per-site zoom, nag
        #   ReduceTimerPrecision   coarse timers break web apps/games, and don't link sites anyway
        #   NavigatorHWConcurrency (exact "2 cores") - the Tiered variant (4/8) stays on instead
        #   MediaCapabilities, VideoElementPlaybackQuality, VideoElementMozFrames
        #                          YouTube uses these to pick codecs/quality; spoofing = stutter
        # Names are Firefox's RFPTargets; an unknown name is ignored, so a rename just turns one off.
        "privacy.fingerprintingProtection.overrides" = builtins.concatStringsSep "," [
          "+AllTargets"
          "-CSSPrefersColorScheme"
          "-CanvasImageExtractionPrompt" "-CanvasExtractionBeforeUserInputIsBlocked" "-CanvasExtractionFromThirdPartiesIsBlocked"
          "-RoundWindowSize" "-SiteSpecificZoom" "-JSLocalePrompt"
          "-ReduceTimerPrecision" "-NavigatorHWConcurrency"
          "-MediaCapabilities" "-VideoElementPlaybackQuality" "-VideoElementMozFrames"
        ];
        # canvas/audio noise is keyed per site; also re-key it daily, so even one site can't
        # recognise you across days by it
        "privacy.resistFingerprinting.randomization.daily_reset.enabled" = true;
        # always ask sites for English (also the most common value = blends in); sites that
        # pick the language from the IP instead (PayPal, Google…) still need the Mullvad exit
        # country or the account's own language setting
        "intl.accept_languages" = "en-US, en";
        "privacy.spoof_english" = 2;
        "privacy.query_stripping.enabled" = true;
        "privacy.globalprivacycontrol.enabled" = true; # "do not sell/share" signal (legally binding in some places)
        "network.http.referer.XOriginTrimmingPolicy" = 2; # cross-site referer = origin only
        "browser.send_pings" = false;

        # -- WebRTC: no local/LAN/Tailscale IPs handed to sites; only the default route
        #    (= the Mullvad tunnel) and the proxy path are used
        "media.peerconnection.ice.default_address_only" = true;
        "media.peerconnection.ice.no_host" = true;
        "media.peerconnection.ice.proxy_only_if_behind_proxy" = true;

        # -- proxies (container-ips): resolve DNS on the proxy side, never locally
        "network.proxy.socks_remote_dns" = true;
        "network.trr.mode" = 5; # DoH off by choice (see DNSOverHTTPS policy)

        # -- no speculative traffic to sites you haven't opened
        "network.prefetch-next" = false;
        "network.dns.disablePrefetch" = true;
        "network.dns.disablePrefetchFromHTTPS" = true;
        "network.predictor.enabled" = false;
        "network.http.speculative-parallel-limit" = 0;
        "browser.places.speculativeConnect.enabled" = false;
        "browser.urlbar.speculativeConnect.enabled" = false;

        # -- address bar: what you type stays local
        "browser.search.suggest.enabled" = false;
        "browser.urlbar.suggest.searches" = false;
        "browser.urlbar.quicksuggest.enabled" = false;
        "browser.urlbar.suggest.quicksuggest.sponsored" = false;
        "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;
        "browser.urlbar.trending.featureGate" = false;
        "browser.urlbar.addons.featureGate" = false;
        "browser.urlbar.mdn.featureGate" = false;
        "browser.urlbar.yelp.featureGate" = false;
        "browser.formfill.enable" = false; # no form history
        "extensions.formautofill.addresses.enabled" = false; # Bitwarden does this
        "extensions.formautofill.creditCards.enabled" = false;

        # -- HTTPS / TLS
        "dom.security.https_only_mode" = true; # http:// only after you click through a warning
        "dom.security.https_only_mode_send_http_background_request" = false;
        "security.ssl.require_safe_negotiation" = true;
        "security.ssl.treat_unsafe_negotiation_as_broken" = true;
        "security.tls.enable_0rtt_data" = false; # 0-RTT is replayable
        "security.cert_pinning.enforcement_level" = 2;
        "security.pki.crlite_mode" = 2; # revocation checks from a local list, no OCSP pings
        "browser.xul.error_pages.expert_bad_cert" = true;
        "network.IDN_show_punycode" = true; # show lookalike unicode domains as xn--… (homograph phishing)

        # -- misc leaks
        "browser.safebrowsing.downloads.remote.enabled" = false; # don't send downloaded file metadata to Google
        "pdfjs.enableScripting" = false;
        "browser.sessionstore.privacy_level" = 2; # session file keeps tabs, not form data/cookies
        "browser.download.start_downloads_in_tmp_dir" = true;
        "browser.helperApps.deleteTempFileOnExit" = true;
        "browser.uitour.enabled" = false;
        "browser.discovery.enabled" = false; # addon recommendations based on usage
        "extensions.getAddons.showPane" = false;
        "extensions.htmlaboutaddons.recommendations.enabled" = false;
        "browser.newtabpage.activity-stream.feeds.telemetry" = false;
        "browser.newtabpage.activity-stream.telemetry" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
        "browser.shopping.experience2023.enabled" = false;
        "browser.ml.chat.enabled" = false;
        "app.normandy.enabled" = false;
        "app.shield.optoutstudies.enabled" = false;
        "datareporting.healthreport.uploadEnabled" = false;
        "datareporting.policy.dataSubmissionEnabled" = false;
        "toolkit.telemetry.enabled" = false;
        "toolkit.telemetry.unified" = false;
        "toolkit.telemetry.server" = "data:,";
        "breakpad.reportURL" = "";
        "browser.tabs.crashReporting.sendReport" = false;
        "browser.crashReports.unsubmittedCheck.autoSubmit2" = false;
      };

      extensions.packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
        #ublock-origin
        sponsorblock
        bitwarden
        return-youtube-dislikes
        privacy-badger
        adnauseam
        remove-youtube-s-suggestions # RYS — hides suggestions, feed, comments, shorts
        auto-containers # opens sites in temporary/permanent containers (domain isolation)
      ] ++ (with zenAddons; [
        thread-only   # reddit: threads + subreddit about/wiki only
        subs-only     # youtube: subscriptions only, no shorts/home/suggestions
        neon-reddit   # reddit terminal theme
        neon-youtube  # youtube terminal theme
        container-ips # every container exits via its own Mullvad server (needs Mullvad connected)
      ]);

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
          "@auto-containers.shajirr"   # auto containers
        ];
      };

      search = {
        default = "ddg";
        force = true;
      };
    };
  };
}
