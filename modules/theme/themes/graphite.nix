{
  lib,
  pkgs,
  ...
}: {
  stylix = {
    polarity = "dark";
    image = ../wallpapers/wp2.jpg;
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Classic";
      size = 24;
    };
    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme.override {color = "black";};
      dark = "Papirus-Dark";
      light = "Papirus-Light";
    };
    base16Scheme = lib.mkForce {
      base00 = "0a0a0a"; # background
      base01 = "161616"; # raised background, borders
      base02 = "2a2a2a"; # selection
      base03 = "5c5c5c"; # comments
      base04 = "8a8a8a"; # muted text
      base05 = "d0d0d0"; # text
      base06 = "e4e4e4";
      base07 = "ffffff"; # brightest text
      base08 = "ffffff"; # errors
      base09 = "c4c4c4";
      base0A = "e8e8e8"; # warnings, accent
      base0B = "b0b0b0";
      base0C = "a0a0a0";
      base0D = "bcbcbc";
      base0E = "909090";
      base0F = "707070";
    };
  };
}
