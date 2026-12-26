{ ... }: {
  flake.nixosModules.base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      options = {
        user.name = lib.mkOption {
          type = lib.types.str;
          description = "Login user owning the deployed app and cron runner";
        };

        user.sshPublicKeys = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Admin SSH public keys for root and the app user";
        };
      };

      config = {
        networking.hostName = "nixos";
        time.timeZone = "Asia/Taipei";
        system.stateVersion = "26.05";

        nix.settings.experimental-features = [
          "nix-command"
          "flakes"
        ];

        security.sudo.wheelNeedsPassword = false;
        services.openssh.enable = true;
        networking.firewall.enable = true;
        networking.firewall.allowedTCPPorts = [ 80 443 ];

        # 2GB zram (capped): swap headroom for docker builds on small VMs
        zramSwap = {
          enable = true;
          algorithm = "zstd";
          memoryPercent = 230;
          memoryMax = 2147483648;
          priority = 100;
        };

        users.users.root.openssh.authorizedKeys.keys = config.user.sshPublicKeys;

        users.users.${config.user.name} = {
          isNormalUser = true;
          extraGroups = [
            "wheel"
            "docker"
          ];
          openssh.authorizedKeys.keys = config.user.sshPublicKeys;
        };

        virtualisation.docker.enable = true;

        environment.systemPackages = with pkgs; [
          neovim
          tmux
          docker
          docker-compose
          git
        ];
      };
    };
}
