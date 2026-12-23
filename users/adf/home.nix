{ ... }: {
  imports = [
    ../../home/core.nix
    ../../home/cpp.nix
    ../../home/chromium.nix
    ../../home/firefox.nix
    ../../home/go.nix
    ../../home/nanocoder.nix
    ../../home/neovim.nix
    ../../home/rust.nix
  ];

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };
}
