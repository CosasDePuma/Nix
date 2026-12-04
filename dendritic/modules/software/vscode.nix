{lib, ...}: {
  flake = {
    darwinModules.software-vscode = {
      homebrew.casks = ["visual-studio-code"];
    };

    homeManagerModules.software-vscode = {
      config,
      pkgs,
      ...
    } @ args: let
      # The darwin module installs VSCode as a Homebrew cask; skip the nixpkgs
      # copy so the app is not installed twice.
      caskInstalled =
        lib.any (cask: (cask.name or cask) == "visual-studio-code")
        (args.osConfig.homebrew.casks or []);
      vsconfig = extras:
        lib.mkMerge [
          {
            enableMcpIntegration = true;
            extensions = with pkgs.vscode-extensions;
              [
                github.copilot-chat
                gruntfuggly.todo-tree
                jnoortheen.nix-ide
                mkhl.direnv
                seatonjiang.gitmoji-vscode
                tamasfe.even-better-toml
              ]
              ++ lib.optional (config.programs.claude-code.enable or false) anthropic.claude-code;
          }
          extras
        ];
    in {
      config.programs.vscode = {
        enable = lib.mkDefault true;
        package = lib.mkIf caskInstalled (lib.mkDefault null);
        profiles = {
          "default" = vsconfig {};
          "python" = vsconfig {
            extensions = with pkgs.vscode-extensions; [ms-python.python];
          };
        };
      };

      # The theme state only exists on Linux rices; on macOS VSCode reads
      # ~/Library/Application Support and the link would dangle.
      config.home.file = lib.mkIf ((config.programs.vscode.enable or false) && pkgs.stdenv.hostPlatform.isLinux) {
        ".config/Code/User/settings.json".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.local/state/theme/vscode.json";
      };
    };

    nixosModules.software-vscode = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [vscode];
    };
  };
}
