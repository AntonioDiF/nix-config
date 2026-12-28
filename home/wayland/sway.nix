{ pkgs, ... }: {
  # Wayland services (waybar, swayidle, …) bind to this target so they start
  # with the Sway session instead of the generic graphical-session.target.
  wayland.systemd.target = "sway-session.target";

  wayland.windowManager.sway = {
    enable = true;

    # The NixOS module (modules/desktop/sway.nix) installs the sway package and
    # registers the SDDM session; Home Manager only writes the config file.
    package = null;
    systemd.enable = true;

    config = {
      modifier = "Mod4";
      terminal = "${pkgs.foot}/bin/foot";
      menu = "${pkgs.fuzzel}/bin/fuzzel";

      input = {
        "*" = {
          xkb_layout = "us";
        };
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
        };
      };

      output."*" = {
        bg = "#1e1e2e solid_color";
      };

      # Use waybar (programs.waybar) instead of the built-in swaybar.
      bars = [];

      startup = [];
    };
  };

  programs.foot.enable = true;
  programs.fuzzel.enable = true;

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 28;
      modules-left = [ "sway/workspaces" "sway/mode" ];
      modules-center = [ "sway/window" ];
      modules-right = [ "pulseaudio" "network" "battery" "clock" "tray" ];
      "sway/workspaces".disable-scroll = true;
      "sway/mode".format = "<span style=\"italic\">{}</span>";
      pulseaudio.format = "vol {volume}%";
      pulseaudio.format-muted = "muted";
      network.format-wifi = "{essid} {signalStrength}%";
      network.format-ethernet = "ethernet";
      network.format-disconnected = "offline";
      battery.format = "{capacity}%";
      clock.format = "{:%a %d %b  %H:%M}";
      tray.spacing = 8;
    };
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", monospace;
        font-size: 13px;
      }
      window#waybar {
        background: #1e1e2e;
        color: #cdd6f4;
      }
    '';
  };

  # Home Manager's services.mako installs the binary but never starts it.
  # swaync ships a proper systemd user service bound to sway-session.target.
  services.swaync.enable = true;

  programs.swaylock.enable = true;

  services.swayidle = {
    enable = true;
    events = {
      "before-sleep" = "${pkgs.swaylock}/bin/swaylock -fF";
      "lock" = "${pkgs.swaylock}/bin/swaylock";
    };
    timeouts = [
      {
        timeout = 300;
        command = "${pkgs.swaylock}/bin/swaylock";
      }
    ];
  };

  # Plasma's polkit-kde-agent only runs inside a Plasma session, so Sway needs
  # its own authentication agent.
  services.polkit-gnome.enable = true;
}
