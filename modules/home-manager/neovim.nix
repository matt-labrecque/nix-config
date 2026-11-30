# Neovim binary and the tools its config needs. nvim/ is plain Lua that
# installs its own plugins with vim.pack, so it works unchanged outside Nix.
{
  config,
  configDir,
  pkgs,
  ...
}:
let
  # Podman Quadlet LSP, not packaged in nixpkgs; upstream ships its deps
  # vendored, so no vendorHash fetch is needed.
  quadlet-lsp = pkgs.buildGoModule {
    pname = "quadlet-lsp";
    version = "0.8.1";
    src = pkgs.fetchFromGitHub {
      owner = "onlyati";
      repo = "quadlet-lsp";
      rev = "v0.8.1";
      hash = "sha256-+C5igLRjA/syVu4oZWQE35XhSjFkh0MonQdKxyVnvO8=";
    };
    vendorHash = null;
    ldflags = [
      "-s"
      "-w"
      "-X github.com/onlyati/quadlet-lsp/internal/data.ProgramVersion=0.8.1"
    ];
    meta = {
      description = "Language server for Podman Quadlet files";
      homepage = "https://github.com/onlyati/quadlet-lsp";
      license = pkgs.lib.licenses.gpl3;
    };
  };
in
{
  programs.neovim = {
    enable = true;
    # Pass HM's provider settings with --cmd; nvim/ owns init.lua
    sideloadInitLua = true;
    # vim.pack clones with git; nvim-treesitter builds parsers with tree-sitter
    # and Xcode's C compiler
    extraPackages = with pkgs; [
      git
      tree-sitter
      websocat
      quadlet-lsp
    ];
  };

  # Linked from the checkout so vim.pack writes nvim-pack-lock.json back into
  # the repo and Lua edits apply without a rebuild.
  xdg.configFile."nvim" = {
    source = config.lib.file.mkOutOfStoreSymlink "${configDir}/modules/home-manager/nvim";
    recursive = false;
  };
}
