{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    inter
    nerd-fonts.jetbrains-mono
    noto-fonts-color-emoji
  ];
}
