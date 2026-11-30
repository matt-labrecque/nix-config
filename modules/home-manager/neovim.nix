# Neovim binary and the tools its config needs. nvim/ is plain Lua that
# installs its own plugins with vim.pack, so it works unchanged outside Nix.
{
  config,
  configDir,
  pkgs,
  ...
}:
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
    ];
  };

  # Linked from the checkout so vim.pack writes nvim-pack-lock.json back into
  # the repo and Lua edits apply without a rebuild.
  xdg.configFile."nvim" = {
    source = config.lib.file.mkOutOfStoreSymlink "${configDir}/modules/home-manager/nvim";
    recursive = false;
  };
}
