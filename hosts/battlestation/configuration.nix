{
  imports = [
    ./hardware-configuration.nix
    ./nvidia.nix
    ../../profiles/workstation.nix
    ../../users/frederik.nix
    ../../modules/workstation-firewall.nix
    ../../modules/gaming.nix
    ../../modules/waydroid.nix
    ../../modules/storage.nix
  ];

  # Home Manager starts Hyprland via zsh.
  services.getty.autologinUser = "frederik";
  personal.nfsShares."/media/shared" = "192.168.1.106:/srv/storage";
  boot.loader.timeout = 5;
  system.stateVersion = "25.05";
}
