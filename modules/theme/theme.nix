{
  config,
  pkgs,
  ...
}: {
  home-manager.users.tahmid = {
    config,
    pkgs,
    ...
  }: let
    c = config.lib.stylix.colors.withHashtag;
    x = config.lib.stylix.colors;

    quickshellTheme = pkgs.writeText "Theme.qml" ''
      pragma Singleton
      import Quickshell
      import QtQuick

      Singleton {
          readonly property string font: "${config.stylix.fonts.monospace.name}"
          readonly property string base00: "${c.base00}"
          readonly property string base01: "${c.base01}"
          readonly property string base04: "${c.base04}"
          readonly property string base05: "${c.base05}"
          readonly property string base08: "${c.base08}"
          readonly property string base0A: "${c.base0A}"
          readonly property string base0B: "${c.base0B}"
          readonly property string base0D: "${c.base0D}"
          readonly property string base0E: "${c.base0E}"
      }
    '';

    rofiColors = pkgs.writeText "colors.rasi" ''
      * {
          bg-col:     ${c.base00};
          bg-col-alt: ${c.base01};
          border-col: ${c.base01};
          fg-col:     ${c.base05};
          fg-bright:  ${c.base07};
          accent:     ${c.base0A};
          main:       ${c.base05};
      }
    '';
  in {
    stylix.targets.gnome.enable = false;
    dconf.settings."org/gnome/desktop/interface".color-scheme =
      if config.stylix.polarity == "light"
      then "prefer-light"
      else "prefer-dark";

    xdg.configFile = {
      "mango/config.conf".text =
        builtins.readFile ../desktop/mango/config.conf
        + ''

          focus_color = 0x${x.base05}ff
          border_color = 0x${x.base01}ff
          cursor_theme = ${config.stylix.cursor.name}
          cursor_size = ${toString config.stylix.cursor.size}
          bind = SUPER, n, spawn, waylock -init-color 0x${x.base00} -input-color 0x${x.base0A} -fail-color 0x${x.base08}

          exec = pkill swaybg; swaybg -i ${config.stylix.image} -m fill
          exec = quickshell kill; quickshell
        '';

      "quickshell".source = pkgs.runCommandLocal "quickshell-config" {} ''
        cp -r ${../desktop/quickshell} $out
        chmod u+w $out
        cp ${quickshellTheme} $out/Theme.qml
      '';

      "rofi".source = pkgs.runCommandLocal "rofi-config" {} ''
        cp -r ${../desktop/rofi} $out
        chmod u+w $out
        cp ${rofiColors} $out/colors.rasi
      '';
    };

    xdg.desktopEntries = {
      qt5ct = {
        name = "Qt5 Settings";
        noDisplay = true;
      };
      qt6ct = {
        name = "Qt6 Settings";
        noDisplay = true;
      };
    };
  };

  environment.systemPackages = with pkgs; [
    dconf
    glib
  ];

  programs.dconf.enable = true;

  environment.sessionVariables = {
    XCURSOR_THEME = config.stylix.cursor.name;
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    GDK_BACKEND = "wayland,x11";
    QT_QPA_PLATFORM = "wayland;xcb";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    ADW_DISABLE_PORTAL = "0";
  };
}
