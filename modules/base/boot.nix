{ pkgs, lib, ... }: {
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Default kernel; hosts can override (mercury uses linuxPackages_latest).
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages;
}
