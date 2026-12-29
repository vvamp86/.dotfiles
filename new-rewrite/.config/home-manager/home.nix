{ config, pkgs, ... }:

{
  imports = [
    ./modules/cli.nix
    ./modules/dev-tools.nix
    ./modules/applications.nix
    ./modules/languages.nix
    ./modules/shell.nix
    ./modules/desktop.nix
  ];

  home.username = "YOUR_USERNAME";
  home.homeDirectory = "/home/YOUR_USERNAME";

  home.stateVersion = "26.11";

  targets.genericLinux.enable = true;

  programs.home-manager.enable = true;
}
