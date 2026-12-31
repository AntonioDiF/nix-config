{ ... }: {
  programs.gh.enable = true; # installs gh; git credential helper is on by default
  programs.git.enable = true; # required for programs.git.settings to apply

  # Token is only exported in interactive bash (mirrors home/tools/nanocoder.nix).
  # If gh/git need it outside interactive shells, wrap programs.gh.package instead:
  # Home Manager uses that package for both gh and its git credential helper.
  programs.bash.initExtra = ''
    if [ -f /run/secrets/github-env ]; then
      set -a
      source /run/secrets/github-env
      set +a
    fi
  '';
}
