{ pkgs, ... }:

{
  home.packages = with pkgs; [
    git
    delta
    direnv
    just
    hyperfine
    gnumake
    cmake
    ninja
    gdb
  ];
}
