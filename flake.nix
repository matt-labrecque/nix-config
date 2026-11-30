{
  description = "Matt Labrecque's nix-darwin configuration for his MacBook";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    omp = {
      url = "github:can1357/oh-my-pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Sliding, tiling window manager for macOS
    paneru = {
      url = "github:karinushka/paneru";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      ...
    }:
    {
      darwinConfigurations = {
        macbook-air = nix-darwin.lib.darwinSystem {
          specialArgs = {
            inherit self inputs;
            # Flake output name; the `rebuild` alias needs it because the
            # hostname (MattBook) differs.
            machine = "macbook-air";
            # macOS account name (short name) and its home folder differ, so
            # the home folder is set explicitly rather than derived.
            username = "mlabrecqu";
            homeDirectory = "/Users/mlabrecque";
            # Absolute path to this checkout. Used for out-of-store symlinks
            # (e.g. nvim, so vim.pack can write its lockfile back into the repo).
            configDir = "/Users/mlabrecque/Development/nix-config";
          };
          modules = [
            ./modules/darwin.nix
            ./machines/macbook-air.nix
          ];
        };
      };

      formatter = {
        aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt-tree;
      };

      checks.aarch64-darwin.macbook-air =
        self.darwinConfigurations.macbook-air.config.system.build.toplevel;

      # Per-project dev shells; scaffold with `nix-init <lang>` (modules/home-manager/nix-init.nix)
      templates = {
        rust = {
          path = ./templates/rust;
          description = "Rust toolchain from rust-toolchain.toml via rust-overlay";
        };
        python = {
          path = ./templates/python;
          description = "Python with uv managing dependencies, Ruff is also installed for LSP";
        };
        node = {
          path = ./templates/node;
          description = "Node.js with bun";
        };
        astro = {
          path = ./templates/astro;
          description = "Astro site dev shell (Node.js toolchain with bun)";
        };
        go = {
          path = ./templates/go;
          description = "Go with gopls, gotools and delve";
        };
        julia = {
          path = ./templates/julia;
          description = "Julia from the official binary (julia-bin)";
        };
        c = {
          path = ./templates/c;
          description = "GCC for compiling and running C/C++ programs";
        };

        zig = {
          path = ./templates/zig;
          description = "Zig from Nix unstable";
        };
      };
    };
}
