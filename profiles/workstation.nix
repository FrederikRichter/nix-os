{ pkgs, lib, ... }: {
  imports = [ ./common.nix ];
  console.keyMap = lib.mkDefault "us";
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Services
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  services.fwupd.enable = true;

  boot = {
    supportedFilesystems = [ "ntfs" ];
    kernelPackages = pkgs.linuxPackages_7_3;
    extraModprobeConfig = ''
      options cfg80211 ieee80211_regdom=DE
    '';
  };
  services.keyd = {
    enable = true;
    keyboards = {
      # The name is just the name of the configuration file, it does not really matter
      default = {
        extraConfig = ''
          [ids]
          *

          [main]
          capslock = esc
          esc = capslock
        '';
      };
    };
  };

  # Networking
  services.resolved.enable = true;

  networking = {
    networkmanager = {
      enable = true;
      wifi.powersave = true;
    };
  };

  # Environment packages
  environment.systemPackages = with pkgs; [
    mesa
    libGL
    libglvnd
    libdrm
    git
    home-manager
    wireguard-tools
    nixvim
  ];

  programs.nix-ld = {
    enable = true;
    libraries = [ pkgs.libc ];
  };

  security.sudo = {
    enable = true;
    extraRules = [
      {
        commands = [
          {
            command = "${pkgs.systemd}/bin/systemctl suspend";
            options = [ "NOPASSWD" ];
          }
          {
            command = "${pkgs.systemd}/bin/reboot";
            options = [ "NOPASSWD" ];
          }
          {
            command = "${pkgs.systemd}/bin/poweroff";
            options = [ "NOPASSWD" ];
          }
        ];
        groups = [ "wheel" ];
      }
    ];
    extraConfig = with pkgs; ''
      Defaults:picloud secure_path="${
        lib.makeBinPath [
          systemd
        ]
      }:/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin"
    '';
  };

  # ssh
  services.fail2ban.enable = true;

  services.openssh = {
    enable = false;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no"; # "yes", "without-password", "prohibit-password", "forced-commands-only", "no"
    };
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.pipewire.extraConfig.pipewire."92-low-latency" = {
    "context.properties" = {
      "default.clock.rate" = 48000;
      "default.clock.quantum" = 32;
    };
  };

  # Hardware
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      Enable = "Source,Sink,Media,Socket";
      ControllerMode = "bredr";

      KernelExperimental = true;
      Experimental = true;

      FastConnectable = true;
    };
  };

  # Security
  security.polkit.enable = lib.mkDefault true;
  security.rtkit.enable = lib.mkDefault true;

  # Thunar
  programs.thunar.enable = true;
  programs.thunar.plugins = with pkgs; [
    thunar-archive-plugin
    thunar-volman
  ];

  services.tumbler.enable = true; # Thumbnail support for images
}
