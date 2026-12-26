# nix/

The NixOS configuration for the deployment host.

```sh
sudo nixos-rebuild switch --flake .#hetzner
```

## Layout

- `nix/config.nix` — host values only: `user.name`, `user.sshPublicKeys`.
- `nix/modules/base.nix` — host config: hostname, users, sudo, timezone, nix settings, openssh/firewall enables, docker, system packages. Declares `user.name` and `user.sshPublicKeys` options consumed from `nix/config.nix`.
- `nix/modules/cron.nix` — per-minute check runner for the app in `~/app`.
- `nix/modules/hetzner/` — platform modifier (Hetzner Cloud, e.g. CX23):
  - `default.nix` — QEMU/KVM guest (virtio, guest agent, growPartition), grub EFI removable, hosts platform.
  - `disk-config.nix` — disko layout; install-time truth only, inert on `switch`.

## First install (server is not NixOS yet)

Boot into the Rescue system (Linux64) from the Hetzner console, then:

```sh
nix run github:nix-community/nixos-anywhere -- \
  --flake .#hetzner \
  --kexec "https://github.com/nix-community/nixos-anywhere/releases/latest/download/nixos-kexec-installer-noninteractive-x86_64-linux.tar.gz" \
  --target-host root@<ip/domain>
```

Confirm deployment is successful

```sh
ssh root@<ip/domain> '
  hostname                      # expect: nixos
  systemctl is-system-running   # expect: running (degraded => check systemctl --failed)
  nixos-rebuild list-generations | head -n 5
'
```

setup app

`nix/modules/cron.nix` + `nix/modules/run.sh` run `~/app/scripts/ci.sh`
every minute as `user.name` from `nix/config.nix` (e.g. `/home/sw/app`).
Without this checkout cron only logs `warn: ... missing, skipping`
to `~/cron/output.log` and nothing deploys.

```sh
ssh <user>@<ip/domain> '
  git clone <repo-url> ~/app
  # future private repo over SSH:
  # git clone git@github.com:<org>/<repo>.git ~/app
  test -x ~/app/scripts/ci.sh
  git -C ~/app status -sb
'
```

Notes:

- Clone as `<user>`, not `root`, at exactly `~/app` (`/home/<user>/app`).
- A plain clone is enough — `scripts/ci.sh` relies on `@{u}` upstream
  tracking via `git fetch`; avoid `--depth` / detached checkouts that
  break it.
- Verify with `tail ~/cron/output.log` and `systemctl status cron`.

## Steady-state updates (already NixOS)

```sh
sudo nixos-rebuild switch \
  --flake .#hetzner \
  --target-host root@<ip/domain>
```

```sh
nix run github:nix-community/nixos-anywhere -- --flake .#hetzner root@<ip>

ssh <ip>
git clone https://github.com/sacrosanctic/temp.git app
cd app
sh ./scripts/ci.sh
```