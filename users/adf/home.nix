{ lib, nixosConfig, ... }: {
  imports =
    [
      ../../home/core.nix
      ../../home/shell.nix
      ../../home/browsers/chromium.nix
      ../../home/browsers/firefox.nix
      ../../home/dev/cpp.nix
      ../../home/dev/go.nix
      ../../home/dev/rust.nix
      ../../home/editors/neovim.nix
      ../../home/tools/github.nix
      ../../home/tools/nanocoder.nix
    ]
    # Sway is only enabled on mercury for now (see hosts/mercury/default.nix).
    ++ lib.optional (nixosConfig.networking.hostName == "mercury")
      ../../home/wayland/sway.nix;

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };
}
