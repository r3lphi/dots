# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

let
  home-manager = builtins.fetchTarball https://github.com/nix-community/home-manager/archive/release-25.11.tar.gz;
in
{
  imports =
    [ # Include the results of the hardware scan.
      (import "${home-manager}/nixos")
      ./hardware-configuration.nix
    ];
   
  nix.nixPath = [
    "nixpkgs=/nix/var/nix/profiles/per-user/root/channels/nixos"
    "nixos-config=/dots/configuration.nix"
    "/nix/var/nix/profiles/per-user/root/channels"
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.availableKernelModules = [ "evdev" ];
  boot.initrd.systemd.enable = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Dubai";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  hardware.uinput.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.displayManager = {
    ly.enable = false;
  };
  services.xserver = {
    enable = true;
    autorun = false;
    
    displayManager.startx.enable = true;
    
    windowManager.dwm = {
      enable = true;
      package = pkgs.dwm.overrideAttrs {
        src = ./dwm;
      };
    };
  };

  # Audio
  services.pulseaudio.enable = false;

  security.rtkit.enable = true; # Enable RealtimeKit for audio purposes

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # Uncomment the following line if you want to use JACK applications
    # jack.enable = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ralph = {
    isNormalUser = true;
    description = "Ralph El Massih";
    extraGroups = [ "networkmanager" "wheel" "uinput" "input" ];
    packages = with pkgs; [];
  };

  home-manager.backupFileExtension = "hm-backup";
  home-manager.users.ralph = { pkgs, ... }: { 
    home.stateVersion = "25.11";
    
    programs.vim = {
      enable = true;
      settings = {
        tabstop = 2;
        shiftwidth = 2;
        expandtab = true;
      };
      plugins = with pkgs.vimPlugins; [
        yuck-vim
      ];
    };

    programs.git = {
      enable = true;
      settings = {
        user.email = "ralphelmassih@gmail.com";
        user.name = "r3lphi";
        init.defaultBranch = "main";
      };
    };

    programs.alacritty = {
      enable = true;
      settings = {
        window.padding = { x = 16; y = 0; };
        window.opacity = 0.85;
        font.offset = { x = 0; y = 0; };
      };
    };

    programs.feh = {
      enable = true;
    };

    programs.firefox = {
      enable = true;
      profiles = {
        default = {
          id = 0;
          name = "Ralph";
          isDefault = true;
        };
      };
      policies = {
        DisableTelementary = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableFirefoxAccounts = true;
        DisableAccounts = true;
      };
      policies.ExtensionSettings = {
        # "*".installation_mode = "blocked"; --makes it so you can't install addons the normal way
        "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4717567/vimium_ff-2.4.2.xpi";
          installation_mode = "force_installed";
        };
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
        };
        "vpn@proton.ch" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4666247/proton_vpn_firefox_extension-1.2.15.xpi";
          installation_mode = "force_installed";
        };
        "{d411c16f-6d54-4442-bea9-7ae36e9aaa22}" = { # Nighttime Stars Animated Theme
          install_url = "https://addons.mozilla.org/firefox/downloads/file/3690848/nighttime_stars_animated_theme-1.0.xpi";
          installation_mode = "force_installed";
        };
      };
    };

    programs.obs-studio = {
      enable = true;

      # optional Nvidia hardware acceleration
      package = (
        pkgs.obs-studio.override {
          cudaSupport = true;
        }
      );

      # plugins = with pkgs.obs-studio-plugins; [
      #   
      # ];
    };

    services.sxhkd = {
      enable = true;
      keybindings = {
        "XF86AudioLowerVolume" = "wpctl set-volume @DEFAULT_SINK@ 0.05- -l 0.0";
        "XF86AudioRaiseVolume" = "wpctl set-volume @DEFAULT_SINK@ 0.05+ -l 1.0";
        "XF86AudioMute"        = "wpctl set-mute @DEFAULT_SINK@ toggle"; 
        "super + e"            = "setxkbmap -layout us && pkill -RTMIN+13 dwmblocks";
        "super + l"            = "setxkbmap -layout latam  && pkill -RTMIN+13 dwmblocks";
        "Print"                = "maim -s | xclip -selection clipboard -t image/png -i";
      };
    };

    programs.bash = {
      enable = true;
      bashrcExtra = "export DISPLAY=nixos:0";
    };

    services.activitywatch = {
      enable = true;
      package = pkgs.aw-server-rust;
      settings = {
        port = 3012;
      };
      watchers = {
        aw-watcher-afk = {
          package = pkgs.activitywatch;
          settings = {
            timeout = 300;
            poll_time = 2;
          };
        };
        aw-watcher-window = {
          package = pkgs.activitywatch;
          settings = {
            poll_time = 1;
            exclude_title = false;
          };
        };
      };
    };

    services.picom = {
      enable = true;
      package = pkgs.picom;
      backend = "glx";
      vSync = false;

      settings = {
        corner-radius = 0;

        blur = {
          method = "dual_kawase";
          strength = 5;
        };

        shadow = true;
      };
    };
    
    programs.lutris.enable = true;

    home.file.".fehbg" = {
      text = ''
        !/bin/sh
        /home/ralph/.nix-profile/bin/feh --no-fehbg --bg-scale '/dots/wallpaper.jpg'  
      '';
      executable = true;
    };

    home.file.".xinitrc".text = ''
      ~/.fehbg &
      xrandr --output DP-0 --mode 2560x1440 --rate 180 --primary --output eDP-1 --off &
      dwm &
      sxhkd &
      dwmblocks      
    '';

    home.packages = with pkgs; [
      # (pkgs.dmenu.overrideAttrs (_: {
      #   src = ./dmenu;
      # }))
      dmenu
      xev
      (pkgs.anki.withAddons [
        pkgs.ankiAddons.review-heatmap
      ])
      # (pkgs.bottles.override {
      #   removeWarningPopup = true;
      # })
      eww
      (pkgs.dwmblocks.overrideAttrs (_: {
        src = fetchGit {
          url = "https://github.com/LukeSmithxyz/dwmblocks.git";
        };
        conf = ./dwmblocks/config.h;
      }))
      lf
      quickshell
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    wineWow64Packages.stable
    qbittorrent
    unzip
    unrar
    protonup-qt
    maim
    xclip
    abiword
    fastfetch
    prismlauncher
  #  wget
  ];

  environment.variables = {
    DISPLAY = "nixos:0";
  };
  
  environment.shellAliases = {
    ed = "vim $(echo $NIX_PATH | awk -F 'nixos-config=' '{print $2}' | awk -F ':' '{print $1}')";
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
    dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
  };

  fonts.packages = with pkgs; [
    roboto-mono
    font-awesome
  ];

  # NVIDIA Drivers
  hardware.graphics = {
    enable = true;
  };

  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
