# User packages and environment. home.username and home.homeDirectory come
# from users.users.<name> via the nix-darwin Home Manager module.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    btop
    fastfetch
    fd
    ffmpeg
    ripgrep
    tinymist
    tree
    typst
  ];

  home.sessionPath = [
    "$HOME/go/bin"
    "$HOME/.local/bin" # pipx
    "$HOME/.lmstudio/bin"
    "$HOME/.cargo/bin" # rustup shims
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    OBSIDIAN_VAULT = "${config.home.homeDirectory}/Documents/zettelkasten";
  };

  home.activation.createDirectories = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$HOME/Development"
  '';

  # Read the Home Manager release notes before changing this value
  home.stateVersion = "26.05";
}
