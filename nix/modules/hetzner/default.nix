{ self, ... }: {
  flake.nixosModules.hetzner =
    { lib, modulesPath, ... }:
    {
      imports = [
        self.nixosModules.hetzner-disk-config
        # self.nixosModules.hetzner-disk-config-with-swap

        # qemu-guest: virtio_* initrd modules, qemu-guest-agent, growPartition,
        # serial console — Hetzner Cloud VMs are standard QEMU/KVM guests
        # https://github.com/NixOS/nixpkgs/blob/nixos-25.05/nixos/modules/virtualisation/qemu-guest.nix
        (modulesPath + "/profiles/qemu-guest.nix")
      ];


      # hardware
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

      # EFI-capable grub installed at the removable path — Hetzner Cloud boots UEFI
      boot.loader.grub = {
        efiSupport = true;
        efiInstallAsRemovable = true;
      };
    };
}
