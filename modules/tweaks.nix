{ config, lib, ... }:
let
  cfg = config.personal.tweaks;
in
{
  options.personal.tweaks = {
    nixDownloads = lib.mkEnableOption "custom Nix download buffering and concurrency with HTTP/2 disabled";
    lowLatencyAudio = lib.mkEnableOption "a 32-frame PipeWire quantum at 48 kHz";
    bluetooth = lib.mkEnableOption "classic Bluetooth mode, fast connections and experimental BlueZ features";
    disableWebkitCompositing = lib.mkEnableOption "the WebKit workaround that disables compositing";
  };

  config = {
    nix.settings = lib.mkIf cfg.nixDownloads {
      http2 = false;
      download-buffer-size = 134217728; # 128 MiB
      max-substitution-jobs = 25;
      http-connections = 50;
    };

    services.pipewire.extraConfig.pipewire."92-low-latency" = lib.mkIf cfg.lowLatencyAudio {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 32;
      };
    };

    hardware.bluetooth.settings.General = lib.mkIf cfg.bluetooth {
      Enable = "Source,Sink,Media,Socket";
      ControllerMode = "bredr";
      KernelExperimental = true;
      Experimental = true;
      FastConnectable = true;
    };

    environment.variables = lib.mkIf cfg.disableWebkitCompositing {
      WEBKIT_DISABLE_COMPOSITING_MODE = 1;
    };
  };
}
