# nix/

The NixOS configuration for the deployment host.

```sh
sudo nixos-rebuild switch --flake .#vps --target-host test.sparkplus.app
```

## First install (server is not NixOS yet)

setup vps:
```sh
hcloud server create \
# --name my-server \
--type cpx02 \
--image debian-13 \
--location sin
```

setup vps:
```sh
nix run github:nix-community/nixos-anywhere -- \
  --flake .#vps \
  --target-host root@test.sparkplus.app
```

setup app:
```sh
ssh test.sparkplus.app '
  git clone https://github.com/sacrosanctic/temp.git ~/app

  # future private repo over SSH:
  # git clone git@github.com:<org>/<repo>.git ~/app

  test -x ~/app/scripts/ci.sh
  git -C ~/app status -sb
'
```

if you OOM during nixos-anywhere, add swap:
```sh
ssh root@<ip-or-domain> '
  fallocate -l 2G /swapfile &&
  chmod 600 /swapfile &&
  mkswap /swapfile &&
  swapon /swapfile &&
  free -h
'
```

From the rescue system, `lsblk` should show the disk as `/dev/sda`. If it
surfaces as `/dev/vda` instead, set `vps.diskDevice` in `nix/config.nix`
before installing.

### Verify install

```sh
ssh root@test.sparkplus.app '
  hostname                      # expect: nixos
  systemctl is-system-running   # expect: running (degraded => check systemctl --failed)
  nixos-rebuild list-generations | head -n 5
'
```

### Set up the app


`nix/modules/cron.nix` + `nix/modules/run.sh` run `~/app/scripts/ci.sh`
every minute as `user.name` from `nix/config.nix` (e.g. `/home/sw/app`).
Without this checkout cron only logs `warn: ... missing, skipping`
to `~/cron/output.log` and nothing deploys.

### App checkout notes

- Clone as `<user>`, not `root`, at exactly `~/app` (`/home/<user>/app`).
- A plain clone is enough — `scripts/ci.sh` relies on `@{u}` upstream
  tracking via `git fetch`; avoid `--depth` / detached checkouts that
  break it.
- Verify with `tail ~/cron/output.log` and `systemctl status cron`.

## Steady-state updates (already NixOS)

```sh
sudo nixos-rebuild switch \
  --flake .#vps \
  --target-host root@test.sparkplus.app
```
