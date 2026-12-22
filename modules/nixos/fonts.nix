{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    gyre-fonts
    fira-mono
    paratype-pt-serif # Resume Font
  ];
}
