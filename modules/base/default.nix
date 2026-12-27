{ ... }: {
  imports = [
    ./boot.nix
    ./nix.nix
    ./user.nix
    ./locale.nix
    ./network.nix
    ./audio.nix
    ./fonts.nix
    ./ssh.nix
    ./printing.nix
    ./packages.nix
    ./raid.nix
  ];
}
