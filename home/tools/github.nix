{ ... }: {
  programs.gh.enable = true; # installs gh; git credential helper is on by default
  programs.git.enable = true; # required for programs.git.settings to apply

  programs.bash.initExtra = ''
    if [ -f /run/secrets/github-env ]; then
      set -a
      source /run/secrets/github-env
      set +a
    fi
  '';
}
