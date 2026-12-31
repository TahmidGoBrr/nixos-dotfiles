{
  pkgs,
  inputs,
  ...
}: {
  imports = [./theme.nix];

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    wireplumber.enable = true;
  };
  services.libinput = {
    enable = true;
    touchpad.naturalScrolling = true;
  };
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
  };
  services.power-profiles-daemon.enable = true;
  services.displayManager.ly.enable = true;
  programs.mango = {
    enable = true;
  };
  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
    config.common.default = ["gtk"];
  };
  programs.gpu-screen-recorder = {
    enable = true;
  };
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ENV{ID_INPUT_TOUCHPAD}=="1", ENV{LIBINPUT_NATURAL_SCROLL}="1", ENV{LIBINPUT_CONFIG_ACCEL_PROFILE}="flat", ENV{LIBINPUT_CONFIG_ACCEL_SPEED}="0.2"

    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ENV{ID_INPUT_MOUSE}=="1", ENV{LIBINPUT_CONFIG_ACCEL_PROFILE}="flat", ENV{LIBINPUT_CONFIG_ACCEL_SPEED}="-0.2"

    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ATTRS{name}=="*a4tech*", ENV{LIBINPUT_CONFIG_ACCEL_PROFILE}="flat", ENV{LIBINPUT_CONFIG_ACCEL_SPEED}="-0.2"

    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ENV{LIBINPUT_TAP_DRAG_LOCK}="0"

  '';

  home-manager.users.tahmid = {pkgs, ...}: {
    home.packages = with pkgs; [
      rofi
      swaybg
      grim
      slurp
      gpu-screen-recorder-gtk
      ironbar
      waylock
      wl-clipboard
      inputs.quickshell.packages.x86_64-linux.default
      inputs.nixgl.packages.x86_64-linux.nixGLIntel
      pavucontrol
      brightnessctl
      libnotify
      libdbusmenu-gtk3
    ];
  };
}
