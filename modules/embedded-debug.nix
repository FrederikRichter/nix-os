{ lib, pkgs, ... }: {
  # atmega debugging
  users.users.frederik.extraGroups = lib.mkAfter [ "dialout" ];

  services.udev.packages = [
    pkgs.openocd
    pkgs.saleae-logic-2
    (pkgs.writeTextDir "etc/udev/rules.d/60-atmega.rules" ''
      # Atmel-ICE (JTAG / ISP / debugWIRE / PDI)
      SUBSYSTEM=="usb", ATTR{idVendor}=="03eb", ATTR{idProduct}=="2140", MODE="0660", TAG+="uaccess"

      # FT2232H on the evaluation board (OpenOCD JTAG and UART)
      SUBSYSTEM=="usb", ATTR{idVendor}=="0403", ATTR{idProduct}=="6010", MODE="0660", TAG+="uaccess"
      KERNEL=="ttyUSB[0-9]*", GROUP="dialout", MODE="0660", TAG+="uaccess"
      KERNEL=="ttyACM[0-9]*", GROUP="dialout", MODE="0660", TAG+="uaccess"
    '')
  ];
}
