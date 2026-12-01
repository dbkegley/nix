{ lib, ... }:
{
  programs.starship = {
    enable = true;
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
