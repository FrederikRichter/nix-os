{
  imports = [
    ./hardware-configuration.nix
    ../../modules/hardware/nvidia.nix
    ../../modules/graphics/hdr.nix
    ../../profiles/workstation.nix
    ../../users/frederik.nix
    ../../modules/workstation-firewall.nix
    ../../modules/gaming.nix
    ../../modules/storage.nix
  ];

  personal.tweaks.disableWebkitCompositing = true;

  # Home Manager starts Hyprland via zsh.
  services.getty.autologinUser = "frederik";
  personal.nfsShares."/media/shared" = "192.168.1.106:/srv/storage";
  boot.loader.timeout = 5;
  system.stateVersion = "25.05";
}
