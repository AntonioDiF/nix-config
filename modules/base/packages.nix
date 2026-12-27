{ pkgs, ... }: {
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    curl
    git
    ripgrep
    # sysstat
    # lm_sensors # for `sensors` command
    usbutils # lsusb
    esptool # flashing Espressif (Xteink X4 Pro) devices
  ];

  # Set the default editor to nvim
  programs.neovim = {
   enable = true;
   defaultEditor = true;
  };
}
