{ pkgs, ... }:

{
  home.packages = with pkgs; [
    btop
    yazi
    sioyek
    zathura
  ];
}
