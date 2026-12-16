{ ... }: {
  imports = [
    ../../home/core.nix
    ../../home/firefox.nix
    ../../home/nanocoder.nix
  ];

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };
}
