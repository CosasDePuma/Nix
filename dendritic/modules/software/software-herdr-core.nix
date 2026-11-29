{lib, ...}: let
  version = "0.1.22";
  releases = {
    aarch64-darwin = {
      target = "macos-aarch64";
      hash = "sha256-kHmNqt76jRJrkO8Lzb6cfdqcbPvwEaJHBlq12jSPNQ4=";
    };
    x86_64-darwin = {
      target = "macos-x86_64";
      hash = "sha256-NRRAQZaehw3bTtzS/Qj9Jt/lzufRjmtIrbJ2+QpIqhk=";
    };
    aarch64-linux = {
      target = "linux-aarch64";
      hash = "sha256-mHV5hSRdRfjXPdheaLE5t/FnwoSIu4nt2YNMP1pc9M8=";
    };
    x86_64-linux = {
      target = "linux-x86_64";
      hash = "sha256-MFTsOZLOgMVxXXIcqp3O+mBWch0V3BE/R1CvznY7pd8=";
    };
  };
  package = pkgs: let
    release = releases.${pkgs.stdenv.hostPlatform.system};
  in
    pkgs.stdenvNoCC.mkDerivation {
      pname = "herdr-core";
      inherit version;
      src = pkgs.fetchurl {
        url = "https://releases.herdr.dev/core/${version}/herdr-core-${release.target}.tar.gz";
        inherit (release) hash;
      };
      sourceRoot = ".";
      # Preserve the upstream macOS code signature and app bundle identity.
      dontFixup = true;
      installPhase = ''
        runHook preInstall
        mkdir -p "$out/bin" "$out/share/doc/herdr-core"
        ${
          if pkgs.stdenv.hostPlatform.isDarwin
          then ''
            mkdir -p "$out/Applications"
            cp -R "Herdr Core.app" "$out/Applications/"
            ln -s "../Applications/Herdr Core.app/Contents/MacOS/herdr-core" "$out/bin/herdr-core"
          ''
          else ''
            install -m755 herdr-core "$out/bin/herdr-core"
          ''
        }
        ln -s herdr-core "$out/bin/hc"
        cp LICENSE THIRD-PARTY-NOTICES "$out/share/doc/herdr-core/"
        runHook postInstall
      '';
      meta = {
        description = "Persistent terminal runtime for Herdr Desktop and coding agents";
        homepage = "https://github.com/herdrdev/herdr-core";
        license = lib.licenses.asl20;
        sourceProvenance = [lib.sourceTypes.binaryNativeCode];
        platforms = builtins.attrNames releases;
        mainProgram = "hc";
      };
    };
in {
  flake = {
    darwinModules.software-herdr-core = {pkgs, ...}: {
      environment.systemPackages = [(package pkgs)];
    };

    homeManagerModules.software-herdr-core = {pkgs, ...}: {
      home.packages = [(package pkgs)];
    };

    nixosModules.software-herdr-core = {pkgs, ...}: {
      environment.systemPackages = [(package pkgs)];
    };
  };
}
