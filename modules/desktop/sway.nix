{ ... }: {
  # Enable the Sway Wayland compositor.
  # This registers the `sway` session with SDDM and wires up XWayland,
  # the wlr/gtk XDG portals, dconf, polkit and PAM for swaylock.
  programs.sway.enable = true;
}
