{lib, ...}: {
  flake = {
    darwinModules.software-tailscale = {
      homebrew.casks = ["tailscale-app"];
    };

    nixosModules.software-tailscale = {pkgs, ...}: {
      services.tailscale = {
        enable = lib.mkDefault true;
        openFirewall = lib.mkDefault true;
        # Backport the Nixpkgs patch release until nixos-unstable catches up.
        package = lib.mkIf (pkgs.tailscale.version == "1.106.4") (lib.mkDefault (pkgs.tailscale.overrideAttrs (final: _: {
          version = "1.106.5";
          src = pkgs.fetchFromGitHub {
            owner = "tailscale";
            repo = "tailscale";
            tag = "v${final.version}";
            hash = "sha256-A8aF0VnBCGVS4tUPtZhesNIFZhhA/Yy6vyNmVWJBV3I=";
          };
        })));
      };
    };
  };
}
