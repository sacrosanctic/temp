{ self, inputs, ... }: {
  flake.nixosConfigurations.hetzner = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.disko.nixosModules.disko
      self.nixosModules.base
      self.nixosModules.cron
      self.nixosModules.hetzner
      ../config.nix
    ];
  };
}
