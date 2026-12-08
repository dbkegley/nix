# AeroSpace: an i3-like tiling window manager for macOS with its own virtual
# workspaces. nix-darwin installs it and runs it as a launchd user agent at
# login with the config generated from `settings`.
#
# AeroSpace workspaces are not macOS Spaces. Keep a single macOS desktop and do
# not use Dock > Options > Assign To, or the two systems fight over windows.
#
# All bindings use `cmd`, so `alt` stays free for apps. With the Option/Command
# swap in darwin.nix, `cmd` is the physical Option key. AeroSpace takes these
# keys before apps see them, so each binding replaces that Cmd shortcut in
# every app.
#
# Grant Accessibility access on first launch (System Settings > Privacy &
# Security > Accessibility).
#
# Monitors, left to right: the built-in display, monitor 1 (the macOS main
# display), and monitor 2.
#   built-in   workspaces 1 (Slack) and J (junk: main windows of background
#              apps, such as 1Password, Zoom and Music)
#   monitor 1  workspaces 2 (Rex) and 4
#   monitor 2  workspaces 3 (Firefox) and 5
# Arrange the displays in this order in System Settings > Displays, and set
# monitor 1 as the main display (Use as > Main display). macOS remembers both
# per monitor.
#
# AeroSpace's bindings win over app shortcuts, but not over macOS system
# shortcuts (System Settings > Keyboard > Keyboard Shortcuts). Do not assign
# those to the Cmd keys bound here.
{ lib, ... }:
let
  workspaces = map toString (lib.range 1 5) ++ [ "J" ];
in
{
  services.aerospace = {
    enable = true;
    settings = {
      # config-version 2 makes persistence explicit: only the workspaces listed
      # in persistent-workspaces stay alive when empty. (Version 1 inferred them
      # from `workspace N` bindings, so removing those made empty workspaces
      # disappear.)
      config-version = 2;
      persistent-workspaces = workspaces;

      mode.main.binding = {
        # h/l carry the focused window to the monitor on the left/right, into
        # that monitor's visible workspace, and follow it. No wrap-around: at
        # the leftmost or rightmost monitor nothing happens.
        cmd-shift-h = "move-node-to-monitor --focus-follows-window left";
        cmd-shift-l = "move-node-to-monitor --focus-follows-window right";
        # j/k carry the focused window to the next/previous workspace on the
        # focused monitor, empty or not, and follow it, so repeated presses keep
        # carrying it. On the built-in display (one workspace) they do nothing.
        cmd-shift-j = "move-node-to-workspace --wrap-around --focus-follows-window next";
        cmd-shift-k = "move-node-to-workspace --wrap-around --focus-follows-window prev";

        cmd-shift-slash = "layout tiles horizontal vertical";
        cmd-shift-comma = "layout accordion horizontal vertical";
        cmd-shift-space = "layout floating tiling";
        cmd-shift-f = "fullscreen";

        cmd-shift-minus = "resize smart -50";
        cmd-shift-equal = "resize smart +50";

        cmd-shift-tab = "workspace-back-and-forth";

        # Jump to the junk workspace J. cmd-shift-tab returns to the workspace
        # you came from.
        cmd-u = "workspace J";

        # App hotkeys (formerly skhd). `open -a` launches the app or focuses it
        # if it is already running, and AeroSpace then switches to the app's
        # workspace.
        cmd-b = "exec-and-forget open -a Firefox";
        cmd-p = "exec-and-forget open -a 1Password";
        cmd-s = "exec-and-forget open -a Slack";
        cmd-semicolon = "exec-and-forget open -a Rex";

        cmd-m = "exec-and-forget open -a 'Mission Control'";

        # cmd-j cycles the windows of the current monitor's workspace in tree
        # order (dfs), so stacked windows are included, and wraps from the last
        # window to the first.
        cmd-j = "focus --boundaries-action wrap-around-the-workspace dfs-next";
        # cmd-k cycles between monitors, focusing each monitor's most recently
        # used window.
        cmd-k = "focus-monitor --wrap-around next";

        # Previous / next workspace on the focused monitor, empty or not,
        # wrapping at the ends. These replace macOS Cmd+H (hide app) and apps'
        # Cmd+L.
        cmd-h = "workspace --wrap-around prev";
        cmd-l = "workspace --wrap-around next";
      };

      # "built-in" is a case-insensitive regex matched against the monitor name
      # ("Built-in Retina Display"). "main" is the display set as Main in System
      # Settings > Displays. A number is the monitor's position, counted from
      # the left, so 3 is the rightmost of three monitors. nix-darwin allows
      # only strings in a pattern list, so the number cannot have a fallback.
      workspace-to-monitor-force-assignment = {
        "1" = "built-in";
        J = "built-in";
        "2" = "main";
        "4" = "main";
        "3" = 3;
        "5" = 3;
      };

      # New windows of these apps go to a fixed workspace. The rules also apply
      # to windows that already exist when AeroSpace starts. Windows of every
      # other app open in the focused workspace on the focused monitor.
      on-window-detected = [
        {
          "if".app-id = "com.tinyspeck.slackmacgap";
          run = "move-node-to-workspace 1";
        }
        # Junk workspace J: only the main window of each background app goes
        # there, matched by its title. Popups and other windows of these apps
        # do not match and open in the focused workspace, for example the
        # 1Password window titled "1Password" and the "Zoom Meeting" window.
        # A rule runs once, when the window opens, so a later title change does
        # not move the window.
        {
          # "<account> — <view> — 1Password"
          "if".app-id = "com.1password.1password";
          "if".window-title-regex-substring = " — 1Password$";
          run = "move-node-to-workspace J";
        }
        {
          "if".app-id = "us.zoom.xos";
          "if".window-title-regex-substring = "^Zoom Workplace$";
          run = "move-node-to-workspace J";
        }
        {
          "if".app-id = "com.apple.Music";
          "if".window-title-regex-substring = "^Music$";
          run = "move-node-to-workspace J";
        }
        {
          "if".app-id = "com.superlogical.rex";
          run = [
            "move-node-to-workspace 2"
          ];
        }
        {
          "if".app-id = "org.mozilla.firefox";
          run = "move-node-to-workspace 3";
        }
      ];
    };
  };

  # AeroSpace hides windows on other workspaces by parking them in a screen
  # corner. Grouping by app keeps Mission Control readable instead of showing
  # those windows as tiny slivers.
  system.defaults.dock.expose-group-apps = true;
}
