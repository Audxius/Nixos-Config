# noctalia/settings.nix — Noctalia 5 shell settings, as a plain attrset.
#
# Imported by ./default.nix, which turns it into ~/.config/noctalia/config.toml.
# Only values that differ from Noctalia's defaults are listed; the full set
# with comments is in the package source's example.toml, or run
# `noctalia config export full`. Changes made in the settings GUI go to
# ~/.local/state/noctalia/settings.toml and win over this file; delete that
# file to fall back to what's here.
{ pkgs }:

{
  shell = {
    font_family = "Noto Sans";
    avatar_path = "/home/audxius/.face";
    time_format = "{:%-I:%M %p}";
    clipboard_auto_paste = "off";
    # Noctalia runs as a user unit (./default.nix); this keeps apps it launched
    # alive when that unit restarts.
    launch_apps_as_systemd_services = true;
    panel.control_center_placement = "attached";
  };

  wallpaper = {
    enabled = true;
    directory = "/etc/nixos/wallpapers";
    fill_mode = "crop";
    transition = [ "fade" "disc" "stripes" "wipe" "honeycomb" ];
    transition_duration = 1500;
  };

  # Colors generated from the wallpaper, as before.
  theme = {
    mode = "dark";
    source = "wallpaper";
    wallpaper_scheme = "vibrant";
  };

  notification = {
    position = "bottom_right";
    layer = "overlay";
  };

  location.address = "Kaunas";
  weather = {
    enabled = true;
    unit = "celsius";
  };

  lockscreen.lock_before_suspend = true;

  idle = {
    pre_action_fade_seconds = 5;
    behavior = {
      screen-off = { timeout = 600; action = "screen_off"; enabled = true; };
      lock = { timeout = 660; action = "lock"; enabled = true; };
      suspend = { timeout = 1800; action = "lock_and_suspend"; enabled = true; };
    };
  };

  bar.main = {
    position = "top";
    background_opacity = 0.93;
    # v4's "framed" bar: flush with the top edge, full width, carved corners.
    margin_edge = 0;
    margin_ends = 0;
    concave_edge_corners = true;
    widget_spacing = 6;

    start = [ "launcher" "workspaces" ];
    center = [ "active_window" "clock" ];
    end = [ "tray" "keyboard_layout" "notifications" "battery" "volume" "privacy" "control-center" ];
  };

  widget = {
    launcher = {
      custom_image = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
    };
    workspaces.labels_only_when_occupied = true;
    active_window = {
      display = "text_only";
      max_length = 600;
      title_scroll = "on_hover";
    };
    clock = {
      format = "{:%Y-%m-%d | %-I:%M %p}";
      tooltip_format = "{:%H:%M %a, %b %d}";
    };
    tray.drawer = true;
    keyboard_layout.show_glyph = false;
    battery.display_mode = "graphic";
    volume.show_label = false;
  };

  dock = {
    enabled = true;
    position = "bottom";
    auto_hide = true;
  };

  control_center.shortcuts = map (type: { inherit type; }) [
    "wifi" "bluetooth" "power_profile" "dark_mode"
    "caffeine" "nightlight" "wallpaper" "notification"
  ];
}
