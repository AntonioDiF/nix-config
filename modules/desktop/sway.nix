{ ... }: {
  # Enable the Sway Wayland compositor.
  # This registers the `sway` session with SDDM and wires up XWayland,
  # the wlr/gtk XDG portals, dconf, polkit and PAM for swaylock.
  programs.sway.enable = true;

  # Plasma 6 pulls this in via `mkDefault true`, but Sway needs it too: it
  # backs `powerprofilesctl` and the waybar power-profiles-daemon module.
  # Enable it explicitly so Sway does not depend on Plasma staying enabled.
  services.power-profiles-daemon.enable = true;
}
