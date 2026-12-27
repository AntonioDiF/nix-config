{ ... }: {
  imports = [
    ../../home/core.nix
    ../../home/shell.nix
    ../../home/browsers/chromium.nix
    ../../home/browsers/firefox.nix
    ../../home/dev/cpp.nix
    ../../home/dev/go.nix
    ../../home/dev/rust.nix
    ../../home/editors/neovim.nix
    ../../home/tools/nanocoder.nix
  ];

  programs.git.settings.user = {
    name = "Antonio Diaz Flores";
    email = "wisky.brandy@hotmail.com";
  };
}
