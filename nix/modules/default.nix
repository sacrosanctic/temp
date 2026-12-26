{ self, inputs, ... }: {
  flake.nixosConfigurations.vps = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.disko.nixosModules.disko
      self.nixosModules.base
      self.nixosModules.cron
      self.nixosModules.vps
      ../config.nix
    ];
  };
}
