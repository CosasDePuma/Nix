{inputs, ...}: {
  flake.darwinModules.airbender = {config, ...}: let
    hostName = "airbender";
  in {
    imports = with inputs.self.darwinModules; [
      # keep-sorted start
      meta-lang-javascript
      meta-office
      service-ssh
      settings-locale
      settings-macos
      settings-nix
      software-antigravity
      software-bitwarden
      software-chatgpt
      software-claude
      software-cleanmymac
      software-discord
      software-homebrew
      software-homemanager
      software-obsidian
      software-openbot
      software-podman
      software-steam
      software-sudo
      software-tailscale
      software-unar
      software-vscode
      software-warp
      software-whatsapp
      software-wireguard
      software-wisprflow
      software-xcode
      # keep-sorted end
    ];

    home-manager.users.${config.system.primaryUser} = {
      home.stateVersion = "26.11";
      imports = with inputs.self.homeManagerModules; [
        # keep-sorted start
        meta-ai
        meta-terminal
        profile-cosasdepuma
        profile-work
        software-spotify
        software-vscode
        software-warp
        software-zed
        # keep-sorted end
      ];
    };

    networking = {
      inherit hostName;
      computerName = hostName;
      localHostName = hostName;
    };

    system.primaryUser = "pumita";
  };

  flake.darwinConfigurations = inputs.self.lib.mkDarwin "aarch64-darwin" "airbender";
}
