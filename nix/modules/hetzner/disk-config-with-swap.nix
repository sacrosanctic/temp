{ ... }: {

  # /dev/sda — virtio-scsi is how the disk surfaces on Hetzner Cloud
  # swap partition exists so the on-target build during nixos-anywhere
  # doesn't OOM on small-RAM VMs (disko swapons during its mount phase)
  flake.nixosModules.hetzner-disk-config-with-swap = { lib, ... }: {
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
              # leave 2GB at the end of the disk for the swap partition
              end = "-2G";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
            swap = {
              size = "100%";
              content = {
                type = "swap";
                # zram (priority 100 in base.nix) absorbs first, disk is overflow
                priority = 10;
              };
            };
          };
        };
      };
    };
  };
}
