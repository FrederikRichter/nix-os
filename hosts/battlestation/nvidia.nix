{ config, pkgs, ... }: {
  services.xserver.videoDrivers = [ "nvidia" ];
  nixpkgs.config.nvidia.acceptLicense = true;

  hardware = {
    nvidia = {
      open = true;
      # Modesetting is required.
      modesetting.enable = true;
      nvidiaSettings = true;
      powerManagement.enable = true;
      package = config.boot.kernelPackages.nvidiaPackages.bleeding_edge;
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
    # GSK_RENDERER = "ngl"; # HOTFIX
    ENABLE_HDR_WSI = 1;
    WEBKIT_DISABLE_COMPOSITING_MODE = 1; # HOTFIX
    MOZ_DISABLE_RDD_SANDBOX = "1"; # UNSAFE
  };

  # HDR fix
  environment.systemPackages = [
    pkgs.vulkan-hdr-layer-kwin6
    pkgs.libva-utils
  ];
}
