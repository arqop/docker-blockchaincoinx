# BlockChainCoinX Core container image

[![Image build](https://github.com/arqop/docker-blockchaincoinx/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-blockchaincoinx/actions/workflows/publish.yml)

This repository builds a Linux amd64 container for the existing BlockChainCoinX Core daemon. The source is pinned to commit `eafb9053be9829982d335e3fc93a8b22750513f5` in the ARQOP fork [https://github.com/arqop/BlockChainCoinX](https://github.com/arqop/BlockChainCoinX). The Dockerfile verifies upstream build inputs by checksum where applicable.

- Image: `ghcr.io/arqop/blockchaincoinx:v1.1.1.1x`
- Source fork: https://github.com/arqop/BlockChainCoinX
- Source commit: `eafb9053be9829982d335e3fc93a8b22750513f5`

BlockChainCoinX is still catching up. The published image reproduces the pinned v1.1.1.1x daemon; confirm the synced tip against independent peers before treating it as canonical.

## Compose

The sample Compose file publishes the P2P port only. RPC remains private on a dedicated Docker bridge. The daemon uses a bind-mounted data directory, outside the image. Copy the existing chain and wallet data into `./blockchaincoinx-data` before startup when migrating an existing node. Set ownership to UID/GID 1000 where needed.

```sh
mkdir -p blockchaincoinx-data
docker compose up -d
```

GitHub Actions builds on pushes to `main` and publishes an immutable version tag when a `v*` Git tag is pushed.
