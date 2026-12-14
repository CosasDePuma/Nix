{lib, ...}: {
  # The dashboard itself; which services it lists, its domain and its API
  # keys are per host.
  flake.nixosModules.service-homepage = {pkgs, ...}: {
    services.homepage-dashboard = {
      enable = lib.mkDefault true;
      # Backport the Nixpkgs update until it reaches nixos-unstable.
      package = lib.mkIf (pkgs.homepage-dashboard.version == "2.9.1") (lib.mkDefault (pkgs.homepage-dashboard.overrideAttrs (final: _: {
        version = "2.10.0";
        src = pkgs.fetchFromGitHub {
          owner = "gethomepage";
          repo = "homepage";
          tag = "v${final.version}";
          hash = "sha256-pezu9krkiHiOqU0eXft4y0eJAFoR1jYWOeZ6FbkNEHI=";
        };
        pnpmDeps = pkgs.fetchPnpmDeps {
          inherit (final) pname version src;
          pnpm = pkgs.pnpm_10;
          fetcherVersion = 3;
          hash = "sha256-HxBqjzHqBPO7ERr5F5s2iyPZkan0yHivERQd9KqYo1k=";
        };
      })));
      listenPort = lib.mkDefault 8082;
      settings = {
        color = lib.mkDefault "slate";
        hideVersion = lib.mkDefault true;
        useEqualHeights = lib.mkDefault true;
      };
    };
  };
}
