# zsh and the CLI tools hooked into it.
{
  configDir,
  machine,
  ...
}:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    shellAliases = {
      ll = "ls -l";
      vim = "nvim";
      nv = "nvim";
      cat = "bat";
      grep = "rg";
      nrd = "npm run dev";
      cdzk = "cd $HOME/Documents/zettelkasten";
      cdd = "cd $HOME/Development";
      cdh = "cd $HOME/Homework";
      cdnix = "cd ${configDir}";
      nixedit = "nvim ${configDir}";
      rebuild = "sudo darwin-rebuild switch --flake ${configDir}#${machine}";
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    settings = builtins.fromTOML (builtins.readFile ./starship.toml);
  };

  programs.bat.enable = true;

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  # Loads a project's flake devShell on cd when it has `use flake` in .envrc.
  # nix-direnv caches the shell and registers a GC root for it.
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
}
