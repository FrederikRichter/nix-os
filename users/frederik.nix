{ pkgs, ... }: {
  # Shell & Users
  programs.zsh.enable = true;

  users.users.frederik = {
    isNormalUser = true;
    description = "Frederik Richter";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
    ];
    shell = pkgs.zsh;
  };
}
