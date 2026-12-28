{ pkgs, lib, ... }:
let
  modifier = "Mod4";

  # Nix string literals have no \uXXXX escape, so decode one via JSON.
  # Only BMP code points are needed for the Nerd Font glyphs used below.
  glyph = hex: builtins.fromJSON "\"\\u${hex}\"";

  # fuzzel menu to switch power profiles from the keyboard.
  powerProfileMenu = pkgs.writeShellScriptBin "power-profile-menu" ''
    profile="$(${pkgs.power-profiles-daemon}/bin/powerprofilesctl list \
      | sed -n 's/^[* ]*\([a-z-]*\):.*/\1/p' \
      | ${pkgs.fuzzel}/bin/fuzzel --dmenu --prompt='Power profile: ')"
    if [ -n "$profile" ]; then
      ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set "$profile"
    fi
  '';
in {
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
      modifier = modifier;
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

      # Extend the default sway bindings rather than replacing them.
      keybindings = lib.mkOptionDefault {
        "${modifier}+Shift+p" = "exec ${powerProfileMenu}/bin/power-profile-menu";
      };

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
      modules-right = [
        "pulseaudio"
        "network"
        "power-profiles-daemon"
        "battery"
        "clock"
        "tray"
      ];
      "sway/workspaces".disable-scroll = true;
      "sway/mode".format = "<span style=\"italic\">{}</span>";

      # U+F026 / U+F027 / U+F028: volume off / down / up.
      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "${glyph "F026"} muted";
        format-icons = [ (glyph "F026") (glyph "F027") (glyph "F028") ];
      };

      # U+F1EB wifi, U+F6FF ethernet, U+F071 disconnected.
      network = {
        format-wifi = "${glyph "F1EB"} {essid} {signalStrength}%";
        format-ethernet = "${glyph "F6FF"} ethernet";
        format-disconnected = "${glyph "F071"} offline";
      };

      # U+F0E7 bolt, U+F24E balance, U+F06C leaf.
      "power-profiles-daemon" = {
        format = "{icon}";
        tooltip-format = "Power profile: {profile}";
        format-icons = {
          default = glyph "F0E7";
          performance = glyph "F0E7";
          balanced = glyph "F24E";
          "power-saver" = glyph "F06C";
        };
      };

      # U+F244..U+F240: battery empty → full; U+F0E7 charging bolt.
      battery = {
        format = "{icon} {capacity}%";
        format-charging = "${glyph "F0E7"} {capacity}%";
        format-icons = [
          (glyph "F244")
          (glyph "F243")
          (glyph "F242")
          (glyph "F241")
          (glyph "F240")
        ];
      };

      # U+F017 clock.
      clock.format = "${glyph "F017"} {:%a %d %b  %H:%M}";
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
      window#waybar > box {
        padding: 0 4px;
      }
      #workspaces button {
        padding: 0 6px;
      }
      #mode,
      #window,
      #pulseaudio,
      #network,
      #power-profiles-daemon,
      #battery,
      #clock,
      #tray {
        padding: 0 8px;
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
