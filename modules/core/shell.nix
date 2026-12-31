{
  pkgs,
  config,
  ...
}: {
  programs.zsh.enable = true;
  users.users.tahmid.shell = pkgs.zsh;
  environment.systemPackages = with pkgs; [
    eza
    bat
    ripgrep
    fd
  ];
  home-manager.users.tahmid = {
    pkgs,
    config,
    ...
  }: {
    programs.bat.enable = true;
    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        character = {
          success_symbol = "[❯](bold green)";
          error_symbol = "[❯](bold red)";
        };
      };
    };
    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultCommand = "fd --type f";
    };
    programs.nix-search-tv.enable = true;
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
    };
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      history = {
        size = 100000;
        save = 100000;
        path = "${config.xdg.dataHome}/zsh/history";
        ignoreDups = true;
        ignoreAllDups = true;
        ignoreSpace = true;
        share = true;
      };
      shellAliases = {
        ls = "eza --icons";
        ll = "eza -lh --icons --git";
        la = "eza -lah --icons --git";
        tree = "eza --tree --icons";
        cat = "bat --paging=never";
        grep = "rg";
        nix-rebuild = "sudo nixos-rebuild switch --flake .dotfiles#taichi -L --show-trace";
        nix-clean = "sudo nix-collect-garbage -d";
        nix-eval = "nix eval ~/.dotfiles#nixosConfigurations.taichi.config.system.build.toplevel.drvPath --show-trace -vv";
        nix-search = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history";
        restart-emacs = "systemctl --user restart emacs";
      };
      plugins = [
        {
          name = "fzf-tab";
          src = pkgs.zsh-fzf-tab;
          file = "share/fzf-tab/fzf-tab.plugin.zsh";
        }
      ];
      initContent = ''
        setopt AUTO_CD
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
        zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
      '';
    };
  };
}
