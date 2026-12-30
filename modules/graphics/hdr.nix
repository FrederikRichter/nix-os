{ pkgs, ... }: {
  environment.variables.ENABLE_HDR_WSI = 1;
  environment.systemPackages = [ pkgs.vulkan-hdr-layer-kwin6 ];
}
