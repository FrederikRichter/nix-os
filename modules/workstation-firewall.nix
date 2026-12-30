{
  networking.firewall = {
    enable = true;
    checkReversePath = false;
    allowedTCPPorts = [ 53317 ];
    allowedUDPPorts = [
      53317
      24727
    ];
  };
}
