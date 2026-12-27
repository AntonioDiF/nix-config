{ pkgs, arkenfox-nixos, firefox-addons, ... }: let
  addons = firefox-addons.legacyPackages.${pkgs.stdenv.hostPlatform.system}.firefox-addons;
in {
  imports = [
    arkenfox-nixos.homeModules.arkenfox
  ];

  programs.firefox = {
    enable = true;

    policies = {
      # NixOS's Firefox module set this; Home Manager's does not.
      DisableAppUpdate = true;

      # Firefox blocks extensions in private windows unless the user enables
      # them per-extension in about:addons.
      ExtensionSettings = {
        "uBlock0@raymondhill.net".private_browsing = true;
        "skipredirect@sblask".private_browsing = true;
        "headereditor-amo@addon.firefoxcn.net".private_browsing = true;
      };
    };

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
        # Use the full upstream user.js defaults, with the overrides below.
        enableAllSections = true;

        # Arkenfox leaves history and downloads intact on shutdown by default.
        # Clear them along with the rest of the sanitize-on-shutdown items.
        "2800"."2812" = {
          "privacy.clearOnShutdown_v2.browsingHistoryAndDownloads".value = true;
          "privacy.clearOnShutdown_v2.downloads".value = true;
        };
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
