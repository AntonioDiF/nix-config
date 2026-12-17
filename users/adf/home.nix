{ ... }: {
  imports = [
    ../../home/core.nix
    ../../home/firefox.nix
    ../../home/nanocoder.nix
    ../../home/neovim.nix
  ];

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };
}
