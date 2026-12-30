{
  description = "NixOS configuration by FrederikRichter";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixvim = {
      url = "github:FrederikRichter/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixvim, ... }:
    let
      overlays = [ nixvim.overlays.default ];
      hosts = {
        nixos-battlestation = ./hosts/battlestation/configuration.nix;
        nixos-ideapad = ./hosts/ideapad/configuration.nix;
      };
      mkHost =
        name: module:
        nixpkgs.lib.nixosSystem {
          modules = [
            {
              networking.hostName = name;
              nixpkgs.overlays = overlays;
            }
            module
          ];
        };
    in
    {
      overlays.default = nixpkgs.lib.composeManyExtensions overlays;
      nixosConfigurations = builtins.mapAttrs mkHost hosts;
    };
}
