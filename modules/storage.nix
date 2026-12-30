{ config, lib, ... }:
{
  options.personal.nfsShares = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = "NFS exports keyed by local mount point.";
  };

  config = lib.mkIf (config.personal.nfsShares != { }) {
    boot.supportedFilesystems = [ "nfs" ];
    fileSystems = lib.mapAttrs (_: device: {
      inherit device;
      fsType = "nfs";
      options = [
        "x-systemd.automount"
        "noauto"
        "x-systemd.idle-timeout=600"
        "x-systemd.mount-timeout=5s"
        "x-gvfs-show"
        "nofail"
        "_netdev"
        "noatime"
      ];
    }) config.personal.nfsShares;
  };
}
