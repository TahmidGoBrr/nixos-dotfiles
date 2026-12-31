{pkgs, ...}: {
  imports = [
    ./nvf.nix
    ./virt.nix
  ];

  networking = {
    networkmanager.enable = true;
    nftables.enable = false;
    firewall = {
      allowedTCPPorts = [53317];
      allowedUDPPorts = [53317];
      trustedInterfaces = ["waydroid0"];
    };
  };

  services = {
    blueman.enable = true;
    flatpak = {
      enable = true;
      packages = [
        "com.github.tchx84.Flatseal"
        "org.vinegarhq.Sober"
        "com.usebottles.bottles"
      ];
      uninstallUnmanaged = true;
    };
  };

  home-manager.users.tahmid = {
    # Enabled through Home Manager so Stylix can theme them
    programs.btop.enable = true; # Task manager
    programs.mpv.enable = true; # Audio & Video player

    home.packages = with pkgs; [
      librewolf # Browser
      kdePackages.dolphin # File manager
      localsend # Wireless file transfer
      motrix # Download manager
      ffmpeg # Multimedia handler
      yt-dlp # Youtube song downloader
      fastfetch # Fetch
      openjdk25 # For minecraft
      steam-run # For minecraft also
      _7zz # Zip
    ];
    xdg.desktopEntries.sklauncher = {
      name = "SKlauncher";
      comment = "Minecraft Launcher";
      exec = "${pkgs.steam-run}/bin/steam-run ${pkgs.openjdk25}/bin/java -jar ${./SKLauncher/SKLauncher.jar}";
      icon = "${./SKLauncher/mc.png}";
      terminal = false;
      categories = ["Game"];
    };
  };
}
