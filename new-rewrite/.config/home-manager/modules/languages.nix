{ pkgs, ... }:

{
  home.packages = with pkgs; [
    python3
    rustc
    cargo
    go
    nodejs
  ];
}
