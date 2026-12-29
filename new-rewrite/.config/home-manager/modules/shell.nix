{ pkgs, ... }:

{
  home.packages = with pkgs; [
    starship
    tmux
  ];

  programs.bash = {
    enable = true;
    enableCompletion = true;
  };

  programs.starship = {
    enable = true;
    enableBashIntegration = true;
  };
}
