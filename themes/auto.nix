{
  mode = "auto";
  darkStartHour = 19;
  lightStartHour = 7;

  dark = import ./dark.nix;
  light = import ./light.nix;
}
