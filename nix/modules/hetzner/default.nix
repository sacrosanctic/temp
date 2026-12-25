{ self, ... }: {
  flake.nixosModules.hetzner =
    { lib, modulesPath, ... }:
    {
      imports = [
        self.nixosModules.hetzner-disk-config

        # qemu-guest: virtio_* initrd modules, qemu-guest-agent, growPartition,
        # serial console — Hetzner Cloud VMs are standard QEMU/KVM guests
        # https://github.com/NixOS/nixpkgs/blob/nixos-25.05/nixos/modules/virtualisation/qemu-guest.nix
        (modulesPath + "/virtualisation/qemu-guest.nix")
      ];

      # hardware
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

      # EFI-capable grub installed at the removable path — Hetzner Cloud boots UEFI
      boot.loader.grub = {
        # no need to set devices, disko will add all devices that have a EF02 partition to the list already
        efiSupport = true;
        efiInstallAsRemovable = true;
      };
    };
}
