# AGENTS.md

Flake-based nix-darwin configuration for one Mac (`macbook-air`,
nixpkgs-unstable), with Home Manager running as a system module. `README.md`
is the public overview; this file covers working on the repo.

## Where things go

|Change|File|
|---|---|
|Nix daemon settings, Home Manager wiring|`modules/nix/settings.nix`|
|macOS system settings, fonts, system packages, Homebrew casks|`modules/darwin.nix`|
|Host-specific values (hostname)|`machines/macbook-air.nix`|
|User packages, shell, CLI tools, git, ghostty, omp, aliases|`modules/home-manager/`, listed in `modules/darwin.nix`|
|Neovim behaviour and plugins|`modules/home-manager/nvim/init.lua` (Lua)|
|Tools Neovim shells out to|`programs.neovim.extraPackages` in `modules/home-manager/neovim.nix`|
|A project dev-shell template|`templates/<lang>/`, the `templates` attrset in `flake.nix`, and the usage string in `modules/home-manager/nix-init.nix`|

`flake.nix` defines `darwinConfigurations.macbook-air`, which imports
`modules/darwin.nix` and `machines/macbook-air.nix`. `modules/darwin.nix`
imports the system modules and lists the Home Manager modules under
`home-manager.users.<username>.imports`. `modules/` holds two kinds of module:
`nix/` (system-level) and `home-manager/` (user-level).

System modules receive `self`, `inputs`, `machine`, `username`,
`homeDirectory`, and `configDir` (the absolute path of the checkout) through
`specialArgs`; `modules/nix/settings.nix` passes the same values to Home
Manager. Use these instead of hardcoding users or paths.

## Verifying changes

Flakes only see files tracked by git. After creating a file, run
`git add -N <file>` or evaluation fails with a missing-path error.

|Changed|Check|
|---|---|
|Anything outside `templates/`|`nix build .#darwinConfigurations.macbook-air.system --no-link`|
|A template|`nix flake init -t <repo>#<lang>` in a temp dir, then `nix develop -c true`|
|Any `.nix` file|`nix fmt` (nixfmt-tree)|

Do not run `rebuild` or `darwin-rebuild switch`: they need sudo and change the
live system. Leave activation to the user.

## Rules

- Do not change `system.stateVersion` or `home.stateVersion`.
- Do not run `nix flake update` or edit `flake.lock` unless asked.
- Do not edit `modules/home-manager/nvim/nvim-pack-lock.json` by hand;
  `vim.pack` writes it.
- Homebrew runs with `cleanup = "zap"`: anything not listed in
  `modules/darwin.nix` is uninstalled on switch. Prefer nixpkgs for
  CLI tools; use casks for GUI apps.
- Keep comments explaining why, in the existing style: a short header comment
  per module for anything non-obvious (manual steps, ports, upstream quirks).
- Keep `README.md` in sync when adding templates or aliases.

## Secrets

Secrets are agenix files in `secrets/`. They cannot be decrypted or created
without the user's SSH key, so never write or modify `.age` files. To add one:

1. Add the recipients to `secrets/secrets.nix`.
2. Ask the user to run `cd secrets && agenix -e <name>.age`.
3. Reference it with `age.secrets.<name>.file = ../secrets/<name>.age;` from a
   file in `modules/`, or `../../secrets/<name>.age` from
   `modules/home-manager/` (example: `modules/home-manager/git.nix`, which
   decrypts with the user's `~/.ssh/id_ed25519`).

## Neovim

`modules/home-manager/nvim/` is plain Lua and must keep working without Nix.
Plugins are added with `vim.pack.add` in `init.lua`, never through Home
Manager. `~/.config/nvim` is an out-of-store symlink to the checkout, so Lua
edits apply without a rebuild and `vim.pack` writes the lockfile back into the
repo. Language servers (`gopls`, `pyright`, `clangd`) are enabled when their
binary is on `PATH`, i.e. from project dev shells, not the system profile.

## Templates

A template has `flake.nix` (same `forAllSystems` shape as the others,
nixpkgs-unstable), an `.envrc` containing `use flake`, and a `.gitignore` with
at least `.direnv/`. Register it in the `templates` attrset in `flake.nix`,
add it to the usage string in `modules/home-manager/nix-init.nix`, and mention
it in `README.md`. `nix-init <lang>` copies the template, overrides its
nixpkgs input to the system's revision, and runs `direnv allow`.
