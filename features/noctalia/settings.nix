# noctalia/settings.nix — Noctalia shell settings, as a plain attrset.
#
# Imported by ./home.nix, which turns it into ~/.config/noctalia/settings.json.
# Edit here and rebuild; changes made in Noctalia's settings GUI don't persist.
{
  settingsVersion = 59;
  bar = {
    barType = "framed";
    position = "top";
    monitors = [ ];
    density = "default";
    showOutline = false;
    showCapsule = false;
    capsuleOpacity = 1;
    capsuleColorKey = "none";
    widgetSpacing = 6;
    contentPadding = 2;
    fontScale = 1;
    enableExclusionZoneInset = false;
    backgroundOpacity = 0.93;
    useSeparateOpacity = false;
    marginVertical = 4;
    marginHorizontal = 4;
    frameThickness = 8;
    frameRadius = 12;
    outerCorners = true;
    hideOnOverview = false;
    displayMode = "always_visible";
    autoHideDelay = 500;
    autoShowDelay = 150;
    showOnWorkspaceSwitch = true;
    widgets = {
      left = [
        {
          colorizeSystemIcon = "none";
          colorizeSystemText = "none";
          customIconPath = "";
          enableColorization = true;
          icon = "rocket";
          iconColor = "none";
          id = "Launcher";
          useDistroLogo = true;
        }
        {
          characterCount = 2;
          colorizeIcons = false;
          emptyColor = "secondary";
          enableScrollWheel = true;
          focusedColor = "primary";
          followFocusedScreen = false;
          fontWeight = "bold";
          groupedBorderOpacity = 1;
          hideUnoccupied = false;
          iconScale = 0.8;
          id = "Workspace";
          labelMode = "index";
          occupiedColor = "secondary";
          pillSize = 0.6;
          showApplications = false;
          showApplicationsHover = false;
          showBadge = true;
          showLabelsOnlyWhenOccupied = true;
          unfocusedIconsOpacity = 1;
        }
      ];
      center = [
        {
          colorizeIcons = false;
          hideMode = "hidden";
          id = "ActiveWindow";
          maxWidth = 10000;
          scrollingMode = "hover";
          showIcon = false;
          showText = true;
          textColor = "none";
          useFixedWidth = false;
        }
        {
          clockColor = "none";
          customFont = "Hack";
          formatHorizontal = "yyyy-MM-dd | h:mm AP";
          formatVertical = "HH mm - dd MM";
          id = "Clock";
          tooltipFormat = "HH:mm ddd, MMM dd";
          useCustomFont = false;
        }
      ];
      right = [
        {
          blacklist = [ ];
          chevronColor = "none";
          colorizeIcons = false;
          drawerEnabled = true;
          hidePassive = false;
          id = "Tray";
          pinned = [ ];
        }
        {
          displayMode = "forceOpen";
          iconColor = "none";
          id = "KeyboardLayout";
          showIcon = false;
          textColor = "none";
        }
        {
          hideWhenZero = false;
          hideWhenZeroUnread = false;
          iconColor = "none";
          id = "NotificationHistory";
          showUnreadBadge = true;
          unreadBadgeColor = "primary";
        }
        {
          deviceNativePath = "__default__";
          displayMode = "graphic";
          hideIfIdle = false;
          hideIfNotDetected = true;
          id = "Battery";
          showNoctaliaPerformance = false;
          showPowerProfiles = true;
        }
        {
          displayMode = "onhover";
          iconColor = "none";
          id = "Volume";
          middleClickCommand = "pwvucontrol || pavucontrol";
          textColor = "none";
        }
        {
          defaultSettings = {
            activeColor = "primary";
            camFilterRegex = "";
            enableToast = true;
            hideInactive = false;
            iconSpacing = 4;
            inactiveColor = "none";
            micFilterRegex = "";
            removeMargins = false;
          };
          id = "plugin:privacy-indicator";
        }
        {
          defaultSettings = {
            autoMount = false;
            fileBrowser = "yazi";
            hideWhenEmpty = false;
            iconColor = "none";
            showBadge = false;
            showNotifications = true;
            terminalCommand = "kitty";
          };
          id = "plugin:usb-drive-manager";
        }
        {
          defaultSettings = {
            clickAction = "panel";
            compactMode = false;
            confirmDisconnectInLockdown = true;
            expiryWarningDays = 7;
            favoriteCountries = [ ];
            refreshInterval = 3000;
            relayClickConnects = true;
            showCityName = false;
            showCountryFlag = true;
            showIp = false;
          };
          id = "plugin:mullvad";
        }
        {
          defaultSettings = {
            compactMode = false;
            defaultPeerAction = "copy-ip";
            hideDisconnected = false;
            hideMullvadExitNodes = true;
            loginServer = "";
            pingCount = 5;
            refreshInterval = 5000;
            showIpAddress = true;
            showPeerCount = true;
            showSearchBar = false;
            sshUsername = "";
            taildropDownloadDir = "~/Downloads";
            taildropEnabled = true;
            taildropReceiveMode = "operator";
            terminalCommand = "";
          };
          id = "plugin:tailscale";
        }
        {
          commandPrefix = "ssh";
          defaultSettings = {
            pollInterval = 10;
            showInactiveHosts = true;
            terminalCommand = "";
          };
          id = "plugin:ssh-sessions";
        }
        {
          colorizeDistroLogo = false;
          colorizeSystemIcon = "none";
          colorizeSystemText = "none";
          customIconPath = "";
          enableColorization = false;
          icon = "noctalia";
          id = "ControlCenter";
          useDistroLogo = false;
        }
      ];
    };
    mouseWheelAction = "none";
    reverseScroll = false;
    mouseWheelWrap = true;
    middleClickAction = "none";
    middleClickFollowMouse = false;
    middleClickCommand = "";
    rightClickAction = "controlCenter";
    rightClickFollowMouse = true;
    rightClickCommand = "";
    screenOverrides = [ ];
  };
  general = {
    avatarImage = "/home/audxius/.face";
    dimmerOpacity = 0.2;
    showScreenCorners = false;
    forceBlackScreenCorners = false;
    scaleRatio = 1;
    radiusRatio = 1;
    iRadiusRatio = 1;
    boxRadiusRatio = 1;
    screenRadiusRatio = 1;
    animationSpeed = 1;
    animationDisabled = false;
    compactLockScreen = false;
    lockScreenAnimations = true;
    lockOnSuspend = true;
    showSessionButtonsOnLockScreen = true;
    showHibernateOnLockScreen = false;
    enableLockScreenMediaControls = false;
    enableShadows = true;
    enableBlurBehind = true;
    shadowDirection = "bottom_right";
    shadowOffsetX = 2;
    shadowOffsetY = 3;
    language = "";
    allowPanelsOnScreenWithoutBar = true;
    showChangelogOnStartup = true;
    telemetryEnabled = false;
    enableLockScreenCountdown = true;
    lockScreenCountdownDuration = 10000;
    autoStartAuth = false;
    allowPasswordWithFprintd = false;
    clockStyle = "custom";
    clockFormat = "hh\\nmm";
    passwordChars = true;
    lockScreenMonitors = [ ];
    lockScreenBlur = 1;
    lockScreenTint = 0;
    keybinds = {
      keyUp = [ "Up" ];
      keyDown = [ "Down" ];
      keyLeft = [ "Left" ];
      keyRight = [ "Right" ];
      keyEnter = [ "Return" "Enter" ];
      keyEscape = [ "Esc" ];
      keyRemove = [ "Del" ];
    };
    reverseScroll = false;
    smoothScrollEnabled = true;
  };
  ui = {
    fontDefault = "Noto Sans";
    fontFixed = "monospace";
    fontDefaultScale = 1;
    fontFixedScale = 1;
    tooltipsEnabled = true;
    scrollbarAlwaysVisible = true;
    boxBorderEnabled = false;
    panelBackgroundOpacity = 0.93;
    translucentWidgets = false;
    panelsAttachedToBar = true;
    settingsPanelMode = "attached";
    settingsPanelSideBarCardStyle = false;
  };
  location = {
    name = "Kaunas";
    weatherEnabled = true;
    weatherShowEffects = true;
    weatherTaliaMascotAlways = false;
    useFahrenheit = false;
    use12hourFormat = true;
    showWeekNumberInCalendar = false;
    showCalendarEvents = true;
    showCalendarWeather = true;
    analogClockInCalendar = false;
    firstDayOfWeek = 1;
    hideWeatherTimezone = false;
    hideWeatherCityName = false;
    autoLocate = false;
  };
  calendar = {
    cards = [
      {
        enabled = true;
        id = "calendar-header-card";
      }
      {
        enabled = true;
        id = "calendar-month-card";
      }
      {
        enabled = true;
        id = "weather-card";
      }
    ];
  };
  wallpaper = {
    enabled = true;
    overviewEnabled = false;
    directory = "/etc/nixos/wallpapers";
    monitorDirectories = [ ];
    enableMultiMonitorDirectories = false;
    showHiddenFiles = false;
    viewMode = "recursive";
    setWallpaperOnAllMonitors = true;
    linkLightAndDarkWallpapers = true;
    fillMode = "crop";
    fillColor = "#000000";
    useSolidColor = false;
    solidColor = "#1a1a2e";
    automationEnabled = false;
    wallpaperChangeMode = "random";
    randomIntervalSec = 300;
    transitionDuration = 1500;
    transitionType = [ "fade" "disc" "stripes" "wipe" "pixelate" "honeycomb" ];
    skipStartupTransition = false;
    transitionEdgeSmoothness = 0.05;
    panelPosition = "follow_bar";
    hideWallpaperFilenames = false;
    useOriginalImages = false;
    overviewBlur = 0.4;
    overviewTint = 0.6;
    useWallhaven = false;
    wallhavenQuery = "";
    wallhavenSorting = "relevance";
    wallhavenOrder = "desc";
    wallhavenCategories = "111";
    wallhavenPurity = "100";
    wallhavenRatios = "";
    wallhavenApiKey = "";
    wallhavenResolutionMode = "atleast";
    wallhavenResolutionWidth = "";
    wallhavenResolutionHeight = "";
    sortOrder = "date_asc";
    favorites = [ ];
  };
  appLauncher = {
    enableClipboardHistory = false;
    autoPasteClipboard = false;
    enableClipPreview = true;
    clipboardWrapText = true;
    enableClipboardSmartIcons = true;
    enableClipboardChips = true;
    clipboardWatchTextCommand = "wl-paste --type text --watch cliphist store";
    clipboardWatchImageCommand = "wl-paste --type image --watch cliphist store";
    position = "center";
    pinnedApps = [ ];
    sortByMostUsed = true;
    terminalCommand = "alacritty -e";
    customLaunchPrefixEnabled = false;
    customLaunchPrefix = "";
    viewMode = "list";
    showCategories = false;
    iconMode = "native";
    showIconBackground = false;
    enableSettingsSearch = true;
    enableWindowsSearch = true;
    enableSessionSearch = true;
    ignoreMouseInput = false;
    screenshotAnnotationTool = "";
    overviewLayer = false;
    density = "default";
  };
  controlCenter = {
    position = "close_to_bar_button";
    diskPath = "/";
    shortcuts = {
      left = [
        {
          id = "Network";
        }
        {
          id = "Bluetooth";
        }
        {
          id = "PowerProfile";
        }
        {
          id = "DarkMode";
        }
      ];
      right = [
        {
          id = "NoctaliaPerformance";
        }
        {
          id = "KeepAwake";
        }
        {
          id = "NightLight";
        }
        {
          id = "WallpaperSelector";
        }
      ];
    };
    cards = [
      {
        enabled = true;
        id = "profile-card";
      }
      {
        enabled = true;
        id = "brightness-card";
      }
      {
        enabled = true;
        id = "audio-card";
      }
      {
        enabled = true;
        id = "shortcuts-card";
      }
      {
        enabled = true;
        id = "weather-card";
      }
      {
        enabled = false;
        id = "media-sysmon-card";
      }
    ];
  };
  systemMonitor = {
    cpuWarningThreshold = 80;
    cpuCriticalThreshold = 90;
    tempWarningThreshold = 80;
    tempCriticalThreshold = 90;
    gpuWarningThreshold = 80;
    gpuCriticalThreshold = 90;
    memWarningThreshold = 80;
    memCriticalThreshold = 90;
    swapWarningThreshold = 80;
    swapCriticalThreshold = 90;
    diskWarningThreshold = 80;
    diskCriticalThreshold = 90;
    diskAvailWarningThreshold = 20;
    diskAvailCriticalThreshold = 10;
    batteryWarningThreshold = 20;
    batteryCriticalThreshold = 5;
    enableDgpuMonitoring = false;
    useCustomColors = false;
    warningColor = "";
    criticalColor = "";
    externalMonitor = "resources || missioncenter || jdsystemmonitor || corestats || system-monitoring-center || gnome-system-monitor || plasma-systemmonitor || mate-system-monitor || ukui-system-monitor || deepin-system-monitor || pantheon-system-monitor";
  };
  noctaliaPerformance = {
    disableWallpaper = true;
    disableDesktopWidgets = true;
  };
  dock = {
    enabled = true;
    position = "bottom";
    displayMode = "auto_hide";
    dockType = "attached";
    backgroundOpacity = 1;
    floatingRatio = 1;
    size = 1;
    onlySameOutput = true;
    monitors = [ ];
    pinnedApps = [ ];
    colorizeIcons = false;
    showLauncherIcon = false;
    launcherPosition = "end";
    launcherUseDistroLogo = false;
    launcherIcon = "";
    launcherIconColor = "none";
    pinnedStatic = false;
    inactiveIndicators = false;
    groupApps = false;
    groupContextMenuMode = "extended";
    groupClickAction = "cycle";
    groupIndicatorStyle = "dots";
    deadOpacity = 0.6;
    animationSpeed = 1;
    sitOnFrame = true;
    showDockIndicator = false;
    indicatorThickness = 3;
    indicatorColor = "primary";
    indicatorOpacity = 0.6;
  };
  network = {
    bluetoothRssiPollingEnabled = false;
    bluetoothRssiPollIntervalMs = 60000;
    networkPanelView = "wifi";
    wifiDetailsViewMode = "grid";
    bluetoothDetailsViewMode = "grid";
    bluetoothHideUnnamedDevices = false;
    disableDiscoverability = false;
    bluetoothAutoConnect = true;
  };
  sessionMenu = {
    enableCountdown = false;
    countdownDuration = 10000;
    position = "center";
    showHeader = true;
    showKeybinds = true;
    largeButtonsStyle = true;
    largeButtonsLayout = "single-row";
    powerOptions = [
      {
        action = "hibernate";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "1";
      }
      {
        action = "shutdown";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "2";
      }
      {
        action = "reboot";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "3";
      }
      {
        action = "logout";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "4";
      }
      {
        action = "lock";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "5";
      }
      {
        action = "suspend";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "6";
      }
      {
        action = "rebootToUefi";
        command = "";
        countdownEnabled = false;
        enabled = true;
        keybind = "7";
      }
      {
        action = "userspaceReboot";
        command = "";
        countdownEnabled = false;
        enabled = false;
        keybind = "";
      }
    ];
  };
  notifications = {
    enabled = true;
    enableMarkdown = false;
    density = "default";
    monitors = [ ];
    location = "bottom_right";
    overlayLayer = true;
    backgroundOpacity = 1;
    respectExpireTimeout = false;
    lowUrgencyDuration = 3;
    normalUrgencyDuration = 8;
    criticalUrgencyDuration = 15;
    clearDismissed = true;
    saveToHistory = {
      low = true;
      normal = true;
      critical = true;
    };
    sounds = {
      enabled = false;
      volume = 0.5;
      separateSounds = false;
      criticalSoundFile = "";
      normalSoundFile = "";
      lowSoundFile = "";
      excludedApps = "discord,firefox,chrome,chromium,edge";
    };
    enableMediaToast = false;
    enableKeyboardLayoutToast = true;
    enableBatteryToast = true;
  };
  osd = {
    enabled = true;
    location = "top_right";
    autoHideMs = 2000;
    overlayLayer = true;
    backgroundOpacity = 1;
    enabledTypes = [ 0 1 2 ];
    monitors = [ ];
  };
  audio = {
    volumeStep = 5;
    volumeOverdrive = false;
    spectrumFrameRate = 30;
    visualizerType = "linear";
    spectrumMirrored = true;
    mprisBlacklist = [ ];
    preferredPlayer = "";
    volumeFeedback = false;
    volumeFeedbackSoundFile = "";
  };
  brightness = {
    brightnessStep = 5;
    enforceMinimum = true;
    enableDdcSupport = false;
    backlightDeviceMappings = [ ];
  };
  colorSchemes = {
    useWallpaperColors = true;
    predefinedScheme = "Noctalia (default)";
    darkMode = true;
    schedulingMode = "off";
    manualSunrise = "06:30";
    manualSunset = "18:30";
    generationMethod = "vibrant";
    monitorForColors = "";
    syncGsettings = true;
  };
  templates = {
    activeTemplates = [ ];
    enableUserTheming = false;
  };
  nightLight = {
    enabled = false;
    forced = false;
    autoSchedule = true;
    nightTemp = "4000";
    dayTemp = "6500";
    manualSunrise = "06:30";
    manualSunset = "18:30";
  };
  hooks = {
    enabled = false;
    wallpaperChange = "";
    darkModeChange = "";
    screenLock = "";
    screenUnlock = "";
    performanceModeEnabled = "";
    performanceModeDisabled = "";
    startup = "";
    session = "";
    colorGeneration = "";
  };
  plugins = {
    autoUpdate = true;
    notifyUpdates = true;
  };
  idle = {
    enabled = true;
    screenOffTimeout = 600;
    lockTimeout = 660;
    suspendTimeout = 1800;
    fadeDuration = 5;
    screenOffCommand = "";
    lockCommand = "";
    suspendCommand = "";
    resumeScreenOffCommand = "";
    resumeLockCommand = "";
    resumeSuspendCommand = "";
    customCommands = "[]";
  };
  desktopWidgets = {
    enabled = false;
    overviewEnabled = true;
    gridSnap = true;
    gridSnapScale = true;
    monitorWidgets = [
      {
        name = "eDP-1";
        widgets = [
          {
            clockColor = "none";
            clockStyle = "digital";
            customFont = "";
            format = "HH:mm\\nd MMMM yyyy";
            id = "Clock";
            roundedCorners = true;
            scale = 1;
            showBackground = true;
            useCustomFont = false;
            x = 20;
            y = 40;
          }
          {
            id = "Weather";
            roundedCorners = true;
            scale = 1.2564182793755905;
            showBackground = true;
            x = 20;
            y = 200;
          }
          {
            diskPath = "/";
            id = "SystemStat";
            layout = "bottom";
            roundedCorners = true;
            scale = 1.2186506749950277;
            showBackground = true;
            statType = "CPU";
            x = 200;
            y = 40;
          }
        ];
      }
    ];
  };
}
