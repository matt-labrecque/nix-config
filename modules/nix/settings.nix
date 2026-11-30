# Nix daemon and Home Manager settings. darwin.nix imports the Home Manager
# and agenix modules and sets home-manager.users.
{
  self,
  inputs,
  machine,
  username,
  homeDirectory,
  configDir,
  ...
}:
{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ username ];
  };
  nix.optimise.automatic = true;
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 30d";
  };

  programs.zsh.enable = true;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Existing files like ~/.zshrc are moved aside instead of failing activation
    backupFileExtension = "before-nix";
    # The system-level specialArgs. Listed explicitly: passing
    # config._module.specialArgs would override Home Manager's modulesPath.
    extraSpecialArgs = {
      inherit
        self
        inputs
        machine
        username
        homeDirectory
        configDir
        ;
    };
    # age.* options for user-level secrets
    sharedModules = [ inputs.agenix.homeManagerModules.default ];
  };
}
