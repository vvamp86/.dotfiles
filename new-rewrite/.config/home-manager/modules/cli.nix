{ pkgs, ... }:

{
  home.packages = with pkgs; [
    ripgrep
    fd
    fzf
    jq
    yq
    bat
    eza
    tree
    unzip
    zip
  ];
}
