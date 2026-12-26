# sv

A SvelteKit demo app powered by [`sv`](https://github.com/sveltejs/cli), served by a Node server in Docker behind Caddy.

## Developing

```sh
pnpm install
pnpm dev

# or start the server and open the app in a new browser tab
pnpm dev -- --open
```

## Building

```sh
pnpm build

# preview the production build
pnpm preview
```

## Code quality

```sh
pnpm lint    # prettier --check + eslint
pnpm format  # prettier --write
pnpm check   # svelte-check
```

## Deployment

The host is NixOS, provisioned from the flake in [`nix/`](./nix/README.md).
Cron runs `scripts/ci.sh` every minute; on new commits it calls
`scripts/deploy.sh`, which builds the container, swaps it in behind a health
check, rolls back on failure, and reloads Caddy.
