# agent-browser: a browser automation CLI for AI agents, from Vercel. It drives
# Chrome, not Firefox. Run `agent-browser install` once per machine to download
# Chrome for Testing into ~/.agent-browser/browsers.
#
# `agent-browser-chrome` starts that Chrome with remote debugging
# on port 9222 and a separate profile in /tmp, so agents can attach to a
# visible browser with `agent-browser --cdp 9222`. The glob picks the first
# downloaded version. zsh expands it when you run the alias, so a new version
# needs no change here. If no Chrome is downloaded, zsh prints "no matches
# found".
#
# home.nix imports this module on macOS only.
{ pkgs, lib, ... }:
{
  home.packages = [ pkgs.unstable.agent-browser ];

  programs.zsh.shellAliases = {
    agent-browser-chrome = lib.concatStringsSep " " [
      "$HOME/.agent-browser/browsers/chrome-*/Google\\ Chrome\\ for\\ Testing.app/Contents/MacOS/Google\\ Chrome\\ for\\ Testing([1])"
      "--remote-debugging-port=9222"
      "--user-data-dir=/tmp/agent-browser-chrome"
    ];
  };
}
