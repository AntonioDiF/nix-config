{ pkgs, ... }: {
  imports = [
    ../../home/core.nix
    ../../home/nanocoder.nix
  ];

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };
}
