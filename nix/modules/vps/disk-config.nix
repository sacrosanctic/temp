{ ... }: {

  # /dev/sda — virtio-scsi is how the disk surfaces on QEMU/KVM VPSes
  # (overridable via vps.diskDevice in nix/config.nix if the disk surfaces
  # as /dev/vda instead)
  # no swap partition — for VMs with enough RAM that the on-target build
  # during nixos-anywhere won't OOM (zram in base.nix still provides headroom)
  flake.nixosModules.vps-disk-config = { lib, config, ... }: {
    disko.devices = {
      disk.main = {
        device = lib.mkDefault config.vps.diskDevice;
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              type = "EF00";
              size = "500M";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            root = {
              # entire disk after the ESP — no swap tail reserved
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
    };
  };
}
