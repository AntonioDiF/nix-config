{ pkgs, ... }: {
  # C/C++ toolchain and supporting tools. NixOS provides no compiler by default.
  home.packages = with pkgs; [
    gcc # gcc, g++, cc, c++ (also the linker rustc shells out to)
    gnumake
    cmake
    ninja
    meson
    pkg-config
    gdb
    bear # generates compile_commands.json for clangd
    ccache
    cppcheck
    clang-tools # clangd, clang-format, clang-tidy
  ];
}
