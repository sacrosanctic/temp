{ ... }: {
  user.name = "sw";
  user.sshPublicKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICaxQB8SoJehD+IMkPc0N1Zdi+buV0DJYobgMxnCidAz"
  ];

  vps.diskDevice = "/dev/sda";
}
