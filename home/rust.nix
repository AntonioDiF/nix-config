{ pkgs, ... }: {
  # Manage ~/.cargo/config.toml and install cargo.
  programs.cargo.enable = true;

  home.packages = with pkgs; [
    rustc
    rustfmt
    clippy
    rust-analyzer
    # rustc shells out to `cc` to link; NixOS provides none by default.
    gcc
  ];
}
