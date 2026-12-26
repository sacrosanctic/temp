{ ... }: {

  # /dev/sda — virtio-scsi is how the disk surfaces on Hetzner Cloud
  # no swap partition — for VMs with enough RAM that the on-target build
  # during nixos-anywhere won't OOM (zram in base.nix still provides headroom)
  flake.nixosModules.hetzner-disk-config = { lib, ... }: {
    disko.devices = {
      disk.main = {
        device = lib.mkDefault "/dev/sda";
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
