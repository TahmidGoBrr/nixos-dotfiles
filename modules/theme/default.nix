{
  config,
  lib,
  pkgs,
  ...
}: let
  themes = {
    gruvbox = ./themes/gruvbox.nix;
    graphite = ./themes/graphite.nix;
  };
  theme = import themes.${config.my.theme} {inherit pkgs;};
in {
  options.my.theme = lib.mkOption {
    type = lib.types.enum (builtins.attrNames themes);
    default = "graphite";
    description = "Main Theme";
  };

  config.stylix = {
    enable = true;
    polarity = theme.polarity;
    base16Scheme = theme.colors;
    image = theme.wallpaper;

    cursor = theme.cursor;
    icons = {enable = true;} // theme.icons;

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.iosevka;
        name = "Iosevka Nerd Font";
      };
      sansSerif = {
        package = pkgs.noto-fonts;
        name = "Noto Sans";
      };
      serif = {
        package = pkgs.noto-fonts;
        name = "Noto Serif";
      };
      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
      sizes = {
        terminal = 11;
        applications = 11;
        popups = 12;
      };
    };

    opacity.terminal = 0.9;

    targets = {
      grub.enable = false;
    };
  };
}
