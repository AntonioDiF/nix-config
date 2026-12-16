{ pkgs, arkenfox-nixos, firefox-addons, ... }: let
  addons = firefox-addons.legacyPackages.${pkgs.stdenv.hostPlatform.system}.firefox-addons;
in {
  imports = [
    ../../home/core.nix
    ../../home/nanocoder.nix
    arkenfox-nixos.homeModules.arkenfox
  ];

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };

  programs.firefox = {
    enable = true;

    # NixOS's Firefox module set this; Home Manager's does not.
    policies.DisableAppUpdate = true;

    arkenfox = {
      enable = true;
      # arkenfox-nixos ships up to 144.0; nixpkgs ships Firefox 160.0, so the
      # version-match warning is expected. Update when arkenfox-nixos catches up.
      version = "144.0";
      disableWarning = true;
    };

    profiles.default = {
      id = 0;
      isDefault = true;

      arkenfox = {
        enable = true;
        # Use the full upstream user.js defaults; no per-section overrides.
        enableAllSections = true;
      };

      extensions.packages = with addons; [
        ublock-origin
        skip-redirect
        header-editor
        multi-account-containers
      ];

      settings = {
        # Auto-enable extensions installed into the profile directory.
        "extensions.autoDisableScopes" = 0;
      };
    };
  };
}
