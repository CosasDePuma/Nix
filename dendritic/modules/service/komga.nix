{lib, ...}: {
  flake.nixosModules.service-komga = {
    # The NixOS service uses pkgs.komga directly, without a package option.
    nixpkgs.overlays = [
      (_: prev: {
        komga =
          if prev.komga.version != "1.30.2"
          then prev.komga
          else
            prev.komga.overrideAttrs (final: _: {
              version = "1.30.3";
              src = prev.fetchurl {
                url = "https://github.com/gotson/komga/releases/download/${final.version}/komga-${final.version}.jar";
                hash = "sha256-0kvZfvOPo84S0a+sMhQzpJbEYrziiWTzM0bfNmtXjGk=";
              };
            });
      })
    ];

    services.komga = {
      enable = lib.mkDefault true;
      openFirewall = lib.mkDefault true;
      settings = {
        server.port = lib.mkDefault 25600;
        delete-empty-collections = lib.mkDefault true;
        delete-empty-read-lists = lib.mkDefault true;
        servlet.session.timeout = lib.mkDefault "7d";
      };
    };
  };
}
