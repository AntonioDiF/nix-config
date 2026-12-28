{ pkgs, ... }: {
  imports = [
    ../../modules/base
    ../../modules/desktop/x11.nix
    ../../modules/desktop/sddm.nix
    ../../modules/desktop/plasma.nix
    ../../modules/desktop/sway.nix
    ../../modules/browsers/chromium.nix
    ./secrets.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "mercury";

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Install Steam.
  programs.steam.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
