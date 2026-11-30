# Entry point for the Mac: module imports, macOS system settings, Homebrew,
# and the Home Manager modules the Mac user gets.
{
  self,
  pkgs,
  inputs,
  username,
  homeDirectory,
  configDir,
  ...
}:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    inputs.agenix.darwinModules.default
    inputs.paneru.darwinModules.paneru
    ./nix/settings.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  # Required for user-scoped options such as system.defaults and homebrew
  system.primaryUser = username;
  # Home Manager takes home.username and home.homeDirectory from this user
  users.users.${username}.home = homeDirectory;

  home-manager.extraSpecialArgs = { inherit configDir; };
  home-manager.users.${username}.imports = [
    ./home-manager/home.nix
    ./home-manager/shell.nix
    ./home-manager/neovim.nix
    # Mac only
    ./home-manager/git.nix
    ./home-manager/ghostty.nix
    ./home-manager/nix-init.nix
    ./home-manager/omp.nix
  ];

  fonts.packages = [ pkgs.nerd-fonts.caskaydia-cove ];

  environment.systemPackages = [
    # agenix CLI for editing secrets/ (see secrets/secrets.nix)
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Sliding, tiling window manager, run as a launchd agent. After the first
  # switch, grant Accessibility in System Settings, then restart it with
  # `launchctl start com.github.karinushka.paneru`. Logs: /tmp/paneru*.log
  # Workspaces are Paneru virtual rows inside a single native Space: delete
  # the extra Desktops in Mission Control by hand, since macOS cannot disable
  # Spaces and the Space list is not declaratively manageable.
  services.paneru = {
    enable = true;
    settings = {

      padding = {
        top = 0;
        bottom = 0;
        left = 0;
        right = 0;
      };
      windows.all = {
        title = ".*";
        horizontal_padding = 4;
        vertical_padding = 4;
      };

      #    decorations.active.border = {
      #      enabled = true;
      #      color = "#89b4fa";
      #      color_night = "#cba6f7";  # used in Dark Mode
      #      width = 2.0;
      #      radius = "auto";          # or a number, e.g. 12.0
      #			};

      options = {
        preset_column_widths = [
          0.25
          0.5
          0.75
        ];
        animation_speed = 16;
        # Moving south past the last row creates a new one; empty rows vanish
        create_virtual_workspace_automatically = true;
        reap_empty_workspaces = true;
      };
      bindings = {
        window_focus_west = [
          "cmd - h"
          "cmd - leftarrow"
        ];
        window_focus_east = [
          "cmd - l"
          "cmd - rightarrow"
        ];
        # Focus within a stack first, then switch virtual workspace rows
        window_virtualfocus_north = [
          "cmd - k"
          "cmd - uparrow"
        ];
        window_virtualfocus_south = [
          "cmd - j"
          "cmd - downarrow"
        ];
        window_virtualmove_north = "alt + shift - k";
        window_virtualmove_south = "alt + shift - j";
        window_virtualnum_1 = "cmd - 1";
        window_virtualnum_2 = "cmd - 2";
        window_virtualnum_3 = "cmd - 3";
        window_virtualnum_4 = "cmd - 4";
        window_virtualmovenum_1 = "alt + shift - 1";
        window_virtualmovenum_2 = "alt + shift - 2";
        window_virtualmovenum_3 = "alt + shift - 3";
        window_virtualmovenum_4 = "alt + shift - 4";
        window_swap_west = [
          "alt + shift - h"
          "alt + shift - leftarrow"
        ];
        window_swap_east = [
          "alt + shift - l"
          "alt + shift - rightarrow"
        ];
        window_center = "alt - c";
        window_resize = "alt - r";
        window_fullwidth = "alt - f";
        quit = "ctrl + alt - q";
      };
    };
  };

  system.defaults = {
    # Disable Press and Hold so keyboard navigation works
    NSGlobalDomain.ApplePressAndHoldEnabled = false;
    # "Displays have separate Spaces" on, which Paneru requires
    spaces.spans-displays = false;
    # Keep macOS from reordering Spaces by recent use
    dock.mru-spaces = false;
  };

  # cleanup = "zap" uninstalls anything not listed here on switch
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = false;
      upgrade = false;
      cleanup = "zap";
    };

    taps = [
    ];

    brews = [
    ];

    casks = [
      "anki"
      "balenaetcher"
      "claude"
      "element"
      "ghostty"
      "gimp"
      "helium-browser"
      "musicbrainz-picard"
      "prismlauncher"
      "protonvpn"
      "proton-mail-bridge"
      "qbittorrent"
      "rectangle"
      "rstudio"
      "steam"
      "tailscale-app"
      "vesktop"
      "vlc"
    ];
  };

  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Read the nix-darwin changelog before changing this value
  system.stateVersion = 7;
}
