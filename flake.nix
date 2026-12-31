{
  description = "ndf — Glassmorphic NixOS & Hyprland Desktop Rice (Quickshell)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: {
    # Home Manager module: import inputs.ndf.homeManagerModules.default
    homeManagerModules.default = import ./nix/module.nix;

    # NixOS font configuration module
    nixosModules.fonts = import ./pkgs/fonts.nix;

    # Theme palettes for direct reuse in NixOS / Home Manager configs
    themes = {
      dark = import ./themes/dark.nix;
      light = import ./themes/light.nix;
      auto = import ./themes/auto.nix;
    };
  };
}
