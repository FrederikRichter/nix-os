{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.xserver.videoDrivers = [ "nvidia" ];
  nixpkgs.config.nvidia.acceptLicense = true;

  hardware = {
    nvidia = {
      open = true;
      # Modesetting is required.
      modesetting.enable = true;
      nvidiaSettings = true;
      powerManagement.enable = true;
      package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.bleeding_edge;
    };
    graphics = {
      enable = true;
      extraPackages = [
        pkgs.nvidia-vaapi-driver
      ];
    };
  };

  environment.variables = {
    GBM_BACKEND = "nvidia-drm";
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  environment.systemPackages = [ pkgs.libva-utils ];
}
