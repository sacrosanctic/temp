{ self, ... }: {
  flake.nixosModules.vps =
    { lib, modulesPath, ... }:
    {
      options.vps.diskDevice = lib.mkOption {
        type = lib.types.str;
        default = "/dev/sda";
        description = "Disk device the installer partitions (check lsblk in the rescue system)";
      };

      imports = [
        self.nixosModules.vps-disk-config
        # self.nixosModules.vps-disk-config-with-swap

        # qemu-guest: virtio_* initrd modules, qemu-guest-agent, growPartition,
        # serial console — VPSes are standard QEMU/KVM guests
        # https://github.com/NixOS/nixpkgs/blob/nixos-25.05/nixos/modules/virtualisation/qemu-guest.nix
        (modulesPath + "/profiles/qemu-guest.nix")
      ];


      # hardware
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

      # EFI-capable grub installed at the removable path — the VPS boots UEFI
      boot.loader.grub = {
        efiSupport = true;
        efiInstallAsRemovable = true;
      };
    };
}
