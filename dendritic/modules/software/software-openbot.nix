{inputs, ...}: let
  package = pkgs: inputs.openbot.packages.${pkgs.stdenv.hostPlatform.system}.default;
in {
  flake = {
    darwinModules.software-openbot = {pkgs, ...}: {
      environment.systemPackages = [(package pkgs)];
    };

    homeManagerModules.software-openbot = {pkgs, ...}: {
      home.packages = [(package pkgs)];
    };

    nixosModules.software-openbot = {pkgs, ...}: {
      environment.systemPackages = [(package pkgs)];
    };
  };
}
