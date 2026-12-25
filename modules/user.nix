# My user: shell, personal packages, git, neovim, dotfiles
{ pkgs, inputs, ... }:

{
  users.users.drspx = {
    isNormalUser = true;
    description = "drspx";
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    # My tools: only on my PATH
    packages = with pkgs; [
      # nix tooling
      statix
      nil
      nixfmt
      dix

      # dev
      clang
      gcc # linker for Rust builds
      pkg-config
      openssl
      rustc
      cargo
      rustfmt
      clippy
      rust-analyzer
      tree-sitter # LazyVim's treesitter needs the CLI
      lazygit
      lsd
      python3
      nodejs
      jdk25
      pkl
      typst
      fastfetch
      rsync

      # gui
      wezterm
      telegram-desktop
      vlc
      qalculate-qt
      spotify
      sioyek

      # kde
      kdePackages.ktorrent
      kdePackages.kate
      kdePackages.kclock

      # gaming
      heroic
      lutris
      protonup-qt

      # cli tools
      mmv
      tealdeer

      (callPackage "${inputs.otpdash}/package.nix" { })

      (kdePackages.callPackage ./kgamma.nix { })
    ];
  };

  programs = {
    fish.enable = true;
    git = {
      enable = true;
      config = {
        user = {
          name = "drspx";
          email = "76571284+drspx@users.noreply.github.com";
        };
        fetch.prune = true;
        push.autoSetupRemote = true;
      };
    };
    neovim = {
      enable = true;
      defaultEditor = true;
    };
    thunderbird = {
      enable = true;
      # Optional extras:
      languagePacks = [
        "da"
        "en-US"
      ];
      policies = {
        Preferences = {
          "intl.regional_prefs.use_os_locales" = {
            Value = true;
            Status = "default";
          };
          "intl.date_time.pattern_override.time_short" = {
            Value = "HH:mm";
            Status = "default";
          };
          "calendar.week.start" = {
            Value = 1;
            Status = "default";
          };
          "calendar.week.d0sundaysoff" = {
            Value = true;
            Status = "default";
          };
          "calendar.week.d1mondaysoff" = {
            Value = false;
            Status = "default";
          };
          "calendar.view.isoWeekNumbering" = {
            Value = true;
            Status = "default";
          };
          # Disable threaded view by default
          "mailnews.default_view_flags" = {
            Value = 0;
            Status = "default";
          };
        };
      };
    };
    firefox.enable = true;
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    # Runtime libraries exposed to unpatched foreign binaries (e.g., Bevy/Rust releases)
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        alsa-lib
        udev
        vulkan-loader
        libGL
        wayland
        libxkbcommon
      ];
    };

    partition-manager.enable = true;

  };

  environment.shellAliases.n = "nvim";

  # Dotfiles live in ./dotfiles and are symlinked into ~/.config (edits apply instantly, no rebuild).
  # "L" never overwrites: move an existing ~/.config/<app> into ./dotfiles first.
  systemd.tmpfiles.rules =
    map (app: "L /home/drspx/.config/${app} - - - - /home/drspx/nixos-config/dotfiles/${app}")
      [
        "wezterm"
        "nvim"
      ];
}
