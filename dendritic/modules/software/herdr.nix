{inputs, ...}: {
  flake = {
    darwinModules.software-herdr = {
      imports = [inputs.self.darwinModules.software-herdr-core];
      homebrew.brews = ["herdr"];
      homebrew.casks = ["herdr-app"];
    };

    homeManagerModules.software-herdr = {
      config,
      lib,
      pkgs,
      ...
    }: let
      cfg = config.programs.herdr;
      installIntegration = agent: envName: configDir:
        lib.hm.dag.entryAfter [
          "linkGeneration"
          "claudeCodeSettings"
          "codexMutableSettings"
          "piCodingAgentMutableSettings"
        ] ''
          run ${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg configDir}
          run ${pkgs.coreutils}/bin/env ${lib.escapeShellArg "${envName}=${configDir}"} \
            ${lib.getExe cfg.package} integration install ${lib.escapeShellArg agent}
        '';
    in {
      config = lib.mkMerge [
        {
          programs.herdr = {
            enable = lib.mkDefault true;
            package = lib.mkDefault inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default;
            settings.onboarding = lib.mkDefault false;
          };
        }
        # Install bundled integrations after Home Manager has written agent
        # settings. Herdr merges its hooks while preserving unrelated settings.
        (lib.mkIf (cfg.enable && cfg.package != null) (lib.mkMerge [
          (lib.mkIf (config.programs.claude-code.enable or false) {
            programs.claude-code.mutableSettings = lib.mkDefault true;
            home.activation.herdrClaudeIntegration =
              installIntegration "claude" "CLAUDE_CONFIG_DIR" config.programs.claude-code.configDir;
          })
          (lib.mkIf (config.programs.codex.enable or false) {
            programs.codex.mutableSettings = lib.mkDefault true;
            home.activation.herdrCodexIntegration = installIntegration "codex" "CODEX_HOME" (
              if config.home.preferXdgDirectories
              then "${config.xdg.configHome}/codex"
              else "${config.home.homeDirectory}/.codex"
            );
          })
          (lib.mkIf (config.programs.opencode.enable or false) {
            programs.opencode.mutableSettings = lib.mkDefault true;
            home.activation.herdrOpencodeIntegration =
              installIntegration "opencode" "OPENCODE_CONFIG_DIR" "${config.xdg.configHome}/opencode";
          })
          (lib.mkIf (config.programs.pi-coding-agent.enable or false) {
            home.activation.herdrPiIntegration =
              installIntegration "pi" "PI_CODING_AGENT_DIR" config.programs.pi-coding-agent.configDir;
          })
        ]))
      ];
    };

    nixosModules.software-herdr = {pkgs, ...}: {
      environment.systemPackages = [
        inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
  };
}
