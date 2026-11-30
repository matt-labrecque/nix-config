# Nix Configuration

nix-darwin and Home Manager configuration for my MacBook Air, pinned to
nixpkgs-unstable.

## Templates

`nix-init <lang>` scaffolds a dev shell from `templates/` and locks its nixpkgs
to the running system's revision.

| Template | Contents |
| --- | --- |
| `astro` | Astro site with the Node.js toolchain and bun |
| `c` | GCC/C++ with clangd |
| `go` | Go, gopls, gotools, and delve |
| `julia` | Julia from the official binary |
| `node` | Node.js and bun |
| `python` | Python with uv, Ruff, and pyright |
| `rust` | Rust toolchain from `rust-toolchain.toml` |
| `zig` | Zig |
