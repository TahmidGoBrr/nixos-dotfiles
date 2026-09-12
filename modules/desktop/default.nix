{pkgs, ...}: {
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
  services.displayManager.ly.enable = true;
  services.dunst = {
    enable = true;
    settings = {
      global = {
        font = "Iosevka Nerd Font 10";
        corner_radius = 0;
        frame_width = 2;
        frame_color = "#fabd2f";
      };
      urgency_low = {
        background = "#282828";
        foreground = "#ebdbb2";
        timeout = 5;
      };
      urgency_normal = {
        background = "#282828";
        foreground = "#ebdbb2";
        timeout = 10;
      };
      urgency_critical = {
        background = "#282828";
        foreground = "#fbf1c7";
        frame_color = "#fb4934";
        timeout = 0;
      };
    };
  };
  programs.waybar = {
    enable = true;
    package = pkgs.waybar.overrideAttrs (oldAttrs: {
      mesonFlags = (oldAttrs.mesonFlags or []) ++ ["-Dexperimental=true"];
    });
  };
  programs.mango = {
    enable = true;
  };
  nixpkgs.overlays = [
    (final: prev: {
      mango = prev.mango.overrideAttrs (oldAttrs: {
        patches =
          (oldAttrs.patches or [])
          ++ [
            ./mango/mangowc-dwl-ipc.patch
          ];
      });
    })
  ];
  xdg.portal = {
    enable = true;
    extraPortals = [pkgs.xdg-desktop-portal-gtk];
    config.common.default = ["gtk"];
  };
  services.udev.extraRules = ''
    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ENV{ID_INPUT_TOUCHPAD}=="1", ENV{LIBINPUT_NATURAL_SCROLL}="1", ENV{LIBINPUT_CONFIG_ACCEL_PROFILE}="flat", ENV{LIBINPUT_CONFIG_ACCEL_SPEED}="0.2"

    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ENV{ID_INPUT_MOUSE}=="1", ENV{LIBINPUT_CONFIG_ACCEL_PROFILE}="flat", ENV{LIBINPUT_CONFIG_ACCEL_SPEED}="0.5"

    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ATTRS{name}=="*a4tech*", ENV{LIBINPUT_CONFIG_ACCEL_PROFILE}="flat", ENV{LIBINPUT_CONFIG_ACCEL_SPEED}="-0.5"

    ACTION=="add|change", KERNEL=="event*", SUBSYSTEM=="input", ENV{LIBINPUT_TAP_DRAG_LOCK}="0"
  '';

  home-manager.users.tahmid = {pkgs, ...}: {
    home.packages = with pkgs; [
      rofi
      swaybg
      grim
      slurp
      waylock
      wl-clipboard
      pamixer
      pavucontrol
      networkmanagerapplet
      brightnessctl
      libnotify
    ];
  };
}
