# Declarative Home Manager module for ndf (Glassmorphic Quickshell Desktop Rice)
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.ndf;
  themes = {
    dark = import ../themes/dark.nix;
    light = import ../themes/light.nix;
    auto = import ../themes/auto.nix;
  };
  selectedTheme = themes.${cfg.theme};
  ndfSrc = builtins.path {
    path = ../.;
    name = "ndf-source";
  };

  stateJson = builtins.toJSON {
    mode = cfg.theme;
    glassOpacity = cfg.glassOpacity;
    borderOpacity = cfg.borderOpacity;
    blurIntensity = cfg.blurIntensity;
    cornerRadius = cfg.cornerRadius;
    accent = cfg.accentColor;
    widgetsVisible = cfg.widgets.enable;
    showBottomBar = cfg.bottomBar.enable;
    showClockCard = cfg.widgets.clock;
    showSystemCard = cfg.widgets.system;
    showNetworkCard = cfg.widgets.network;
    showTogglesCard = cfg.widgets.quickToggles;
    showWeatherCard = cfg.widgets.weather;
  };
in
{
  options.programs.ndf = {
    enable = lib.mkEnableOption "ndf — Glassmorphic NixOS/Hyprland Quickshell desktop rice";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.quickshell;
      description = "Quickshell package used to run ndf.";
    };

    theme = lib.mkOption {
      type = lib.types.enum [ "dark" "light" "auto" ];
      default = "dark";
      description = "Neon Glass color theme mode (synced with themes/*.nix).";
    };

    glassOpacity = lib.mkOption {
      type = lib.types.float;
      default = 0.72;
      description = "Liquid Glass crystal veil & legibility opacity (0.15–1.00).";
    };

    borderOpacity = lib.mkOption {
      type = lib.types.float;
      default = 0.30;
      description = "1px specular glass border opacity (0.08–0.65).";
    };

    blurIntensity = lib.mkOption {
      type = lib.types.float;
      default = 0.80;
      description = "Blur intensity hint (0.00–1.00).";
    };

    cornerRadius = lib.mkOption {
      type = lib.types.int;
      default = 22;
      description = "Base squircle corner radius for cards and modals (6–30 px).";
    };

    bottomBar.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Show the floating Liquid Glass bottom taskbar / app dock.";
    };

    accentColor = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Optional hex accent override (empty string uses active theme default).";
    };

    widgets = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable pinned desktop glass cards layer.";
      };
      clock = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Show the Clock/Date desktop card.";
      };
      system = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Show the System Monitor desktop card.";
      };
      network = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Show the Network throughput desktop card.";
      };
      quickToggles = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Show the Quick Toggles desktop card.";
      };
      weather = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Enable optional local weather lookup via wttr.in.";
      };
    };

    hyprland.enableBlurSnippet = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install the Hyprland blur & layerrule snippet to ~/.config/ndf/hyprland.conf.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      cfg.package
      wireplumber
      brightnessctl
      networkmanager
      bluez
      playerctl
      curl
      inter
      nerd-fonts.jetbrains-mono
      noto-fonts-color-emoji
    ];

    # Deploy ndf QML shell to ~/.config/quickshell/ndf
    xdg.configFile."quickshell/ndf".source = ndfSrc;

    # Persist declarative settings where shell.qml reads them at startup
    xdg.configFile."ndf/state.json".text = stateJson + "\n";

    # Export active theme reference as JSON for external tools/scripts
    xdg.configFile."ndf/theme.json".text = builtins.toJSON selectedTheme + "\n";

    # Ready-to-source Hyprland blur, layerrule & IPC keybind snippet
    xdg.configFile."ndf/hyprland.conf" = lib.mkIf cfg.hyprland.enableBlurSnippet {
      source = ./hyprland.conf;
    };
  };
}
