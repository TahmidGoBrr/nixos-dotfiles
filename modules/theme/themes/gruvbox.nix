{pkgs}: {
  polarity = "dark";
  wallpaper = ../wallpapers/wp1.jpg;
  cursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
  };
  icons = {
    package = pkgs.papirus-icon-theme;
    dark = "Papirus-Dark";
    light = "Papirus-Light";
  };
  colors = {
    base00 = "282828"; # background
    base01 = "3c3836"; # raised background, borders
    base02 = "504945"; # selection
    base03 = "665c54"; # comments
    base04 = "bdae93"; # muted text
    base05 = "ebdbb2"; # text
    base06 = "f2e5bc";
    base07 = "fbf1c7"; # brightest text
    base08 = "fb4934"; # red
    base09 = "fe8019"; # orange
    base0A = "fabd2f"; # yellow
    base0B = "b8bb26"; # green
    base0C = "8ec07c"; # cyan
    base0D = "83a598"; # blue
    base0E = "d3869b"; # magenta
    base0F = "d65d0e"; # brown
  };
}
