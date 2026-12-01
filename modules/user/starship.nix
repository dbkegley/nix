{ lib, pkgs, ... }:
{
  programs.starship = {
    enable = true;
    package = pkgs.unstable.starship;
    enableZshIntegration = true;
    settings = {
      add_newline = true;
      format = lib.concatStrings [
        "$username"
        "$hostname"
        "$directory"
        "$vcs"
        "$sudo"
        "$cmd_duration"
        "$line_break"
        "$jobs"
        "$time"
        "$status"
        "$os"
        "$shell"
        "$character"
      ];
      vcs = {
        order = [
          "jj"
          "git"
          "hg"
          "pijul"
          "fossil"
        ];
      };
    };
  };
}
