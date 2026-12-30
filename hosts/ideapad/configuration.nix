{
  imports = [
    ./hardware-configuration.nix
    ./power.nix
    ../../modules/embedded-debug.nix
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
  personal.nfsShares."/media/shared-tailscale" = "radxa-zero3:/srv/storage";
  services.blueman.enable = true;
  # AMD
  hardware.cpu.amd.updateMicrocode = true;
  hardware.enableAllFirmware = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.tailscale.enable = true;
  system.stateVersion = "25.11";
}
