{ pkgs, ... }: {
  # Install the Go toolchain and manage `go env` declaratively
  # (~/.config/go/env). Disable telemetry.
  programs.go = {
    enable = true;
    telemetry.mode = "off";
  };

  home.packages = with pkgs; [
    gopls
    go-tools
    delve
    gofumpt
  ];
}
