{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    libx11
    libxft
    libxinerama
    xorgproto
    xauth
    xrandr
    xset
    xsetroot
    xclip
    xdotool
    feh
    maim
    slock
    kdePackages.polkit-kde-agent-1
  ];

  services.xserver.displayManager.sessionCommands = ''
    if [ -f "$HOME/.Xresources" ]; then
      ${pkgs.xrdb}/bin/xrdb -merge "$HOME/.Xresources"
    fi

    ${pkgs.xrandr}/bin/xrandr --auto
    ${pkgs.xset}/bin/xset s off
    ${pkgs.xset}/bin/xset r rate 200 35
    ${pkgs.xset}/bin/xset -dpms
    ${pkgs.xsetroot}/bin/xsetroot -cursor_name left_ptr

    ${pkgs.kdePackages.polkit-kde-agent-1}/libexec/polkit-kde-authentication-agent-1 &

    if [ -f "$HOME/.dotfiles/modules/desktop/wp.jpg" ]; then
      ${pkgs.feh}/bin/feh --bg-fill "$HOME/.dotfiles/modules/desktop/wp.jpg" &
    else
      ${pkgs.xsetroot}/bin/xsetroot -solid "#282828"
    fi
  '';
  services.picom = {
    enable = true;
    backend = "glx";
    vSync = true;
    activeOpacity = 1.0;
    inactiveOpacity = 0.8;
    settings = {
      corner-radius = 0;
      blur = {
        method = "dual_kawase";
        strength = 5;
      };
    };
  };
}
