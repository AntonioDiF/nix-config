{ pkgs, lib, ... }:
let
  modifier = "Mod4";

  # Nix string literals have no \uXXXX escape, so decode one via JSON.
  # Only BMP code points are needed for the Nerd Font glyphs used below.
  glyph = hex: builtins.fromJSON "\"\\u${hex}\"";

  # Named Nerd Font glyphs used in the waybar modules below.
  glyphs = {
    # U+F026 / U+F027 / U+F028: volume off / down / up.
    volume-muted = glyph "F026";
    volume-low = glyph "F027";
    volume-high = glyph "F028";

    # U+F1EB wifi, U+F6FF ethernet, U+F071 disconnected.
    wifi = glyph "F1EB";
    ethernet = glyph "F6FF";
    offline = glyph "F071";

    # U+F0E7 bolt, U+F24E balance, U+F06C leaf.
    power-bolt = glyph "F0E7";
    power-balanced = glyph "F24E";
    power-saver = glyph "F06C";

    # U+F244..U+F240: battery empty → full.
    battery-empty = glyph "F244";
    battery-low = glyph "F243";
    battery-mid = glyph "F242";
    battery-high = glyph "F241";
    battery-full = glyph "F240";

    # U+F017 clock.
    clock = glyph "F017";
  };

  # fuzzel menu to switch power profiles from the keyboard.
  powerProfileMenu = pkgs.writeShellApplication {
    name = "power-profile-menu";
    runtimeInputs = with pkgs; [
      power-profiles-daemon
      fuzzel
      gnused
    ];
    text = ''
      profile="$(powerprofilesctl list \
        | sed -n 's/^[* ]*\([a-z-]*\):.*/\1/p' \
        | fuzzel --dmenu --prompt='Power profile: ' || true)"
      if [ -n "$profile" ]; then
        powerprofilesctl set "$profile"
      fi
    '';
  };

  # Absolute paths for the media/brightness/screenshot bindings below.
  pactl = lib.getExe' pkgs.pulseaudio "pactl";
  playerctl = lib.getExe pkgs.playerctl;
  brightnessctl = lib.getExe pkgs.brightnessctl;
  grim = lib.getExe pkgs.grim;

  # swaylock-effects adds --clock/--image/effects on top of upstream swaylock.
  # The committed placeholder is used by default; a local photo placed at
  # $XDG_DATA_HOME/swaylock/background.{jpg,jpeg,png,svg} takes precedence
  # without having to commit a personal image to the repo.
  swaylockEffects = lib.getExe pkgs.swaylock-effects;
  swaylockWrapper = pkgs.writeShellApplication {
    name = "swaylock";
    text = ''
      dataHome="''${XDG_DATA_HOME:-$HOME/.local/share}"
      for ext in jpg jpeg png svg; do
        candidate="$dataHome/swaylock/background.$ext"
        if [ -r "$candidate" ]; then
          exec ${swaylockEffects} -i "$candidate" "$@"
        fi
      done
      exec ${swaylockEffects} "$@"
    '';
  };
  swaylock = lib.getExe swaylockWrapper;

  # swayidle runs under systemd, where SWAYSOCK can become stale (for example
  # if another sway instance exported a socket path). Resolve a live socket
  # from the running compositor before calling swaymsg.
  swaymsgSession = pkgs.writeShellApplication {
    name = "swaymsg-session";
    runtimeInputs = [ pkgs.sway pkgs.procps ];
    text = ''
      socket="''${SWAYSOCK:-}"
      if [ -z "$socket" ] || ! swaymsg -s "$socket" -t get_version >/dev/null 2>&1; then
        socket=""
        for pid in $(pgrep --uid "$UID" --exact sway || true); do
          candidate="''${XDG_RUNTIME_DIR:-/run/user/$UID}/sway-ipc.$UID.$pid.sock"
          if swaymsg -s "$candidate" -t get_version >/dev/null 2>&1; then
            socket="$candidate"
            break
          fi
        done
      fi
      if [ -z "$socket" ]; then
        echo "swaymsg-session: no live sway IPC socket found" >&2
        exit 1
      fi
      exec swaymsg -s "$socket" "$@"
    '';
  };

  # Used by swayidle to power outputs off/on while the screen is locked.
  swaymsg = lib.getExe swaymsgSession;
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
      terminal = lib.getExe pkgs.foot;
      menu = lib.getExe pkgs.fuzzel;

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
        "${modifier}+Shift+p" = "exec ${lib.getExe powerProfileMenu}";
        "${modifier}+Escape" = "exec ${swaylock}";

        # Override the default exit binding to use -B (no terminal): swaynag
        # otherwise tries to run the action in $TERMINAL, which is unset here.
        "${modifier}+Shift+e" =
          "exec swaynag -t warning -m 'You pressed the exit shortcut. Do you really want to exit sway? This will end your Wayland session.' -B 'Yes, exit sway' 'swaymsg exit'";
      };

      startup = [];
    };

    # Hardware media/brightness/screenshot keys. These need the --locked flag
    # (so they still work on the lock screen), which the keybindings attrset
    # cannot express, so they are added as raw config lines.
    extraConfig = ''
      bindsym --locked XF86AudioMute exec ${pactl} set-sink-mute @DEFAULT_SINK@ toggle
      bindsym --locked XF86AudioLowerVolume exec ${pactl} set-sink-volume @DEFAULT_SINK@ -5%
      bindsym --locked XF86AudioRaiseVolume exec ${pactl} set-sink-volume @DEFAULT_SINK@ +5%
      bindsym --locked XF86AudioMicMute exec ${pactl} set-source-mute @DEFAULT_SOURCE@ toggle
      bindsym --locked XF86AudioPlay exec ${playerctl} play-pause
      bindsym --locked XF86AudioPause exec ${playerctl} play-pause
      bindsym --locked XF86AudioPrev exec ${playerctl} previous
      bindsym --locked XF86AudioNext exec ${playerctl} next
      bindsym --locked XF86AudioStop exec ${playerctl} stop
      bindsym --locked XF86MonBrightnessDown exec ${brightnessctl} set 5%-
      bindsym --locked XF86MonBrightnessUp exec ${brightnessctl} set 5%+
      bindsym Print exec ${grim}
    '';
  };

  # Home Manager only adds a sway reload hook when it manages the sway
  # package. package is null here (the NixOS module installs sway), so reload
  # sway ourselves after activation; otherwise keybinding changes stay inert
  # until the session is restarted.
  home.activation.reloadSway = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ ! -v DRY_RUN ]]; then
      ${swaymsg} reload >/dev/null 2>&1 || true
    fi
  '';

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

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "${glyphs.volume-muted} muted";
        format-icons = [
          glyphs.volume-muted
          glyphs.volume-low
          glyphs.volume-high
        ];
      };

      network = {
        format-wifi = "${glyphs.wifi} {essid} {signalStrength}%";
        format-ethernet = "${glyphs.ethernet} ethernet";
        format-disconnected = "${glyphs.offline} offline";
      };

      "power-profiles-daemon" = {
        format = "{icon}";
        tooltip-format = "Power profile: {profile}";
        format-icons = {
          default = glyphs.power-bolt;
          performance = glyphs.power-bolt;
          balanced = glyphs.power-balanced;
          "power-saver" = glyphs.power-saver;
        };
      };

      battery = {
        format = "{icon} {capacity}%";
        format-charging = "${glyphs.power-bolt} {capacity}%";
        format-icons = [
          glyphs.battery-empty
          glyphs.battery-low
          glyphs.battery-mid
          glyphs.battery-high
          glyphs.battery-full
        ];
      };

      clock.format = "${glyphs.clock} {:%a %d %b  %H:%M}";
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

  programs.swaylock = {
    enable = true;
    # Install the wrapper so `swaylock` on PATH also honors the local photo.
    package = swaylockWrapper;
    settings = {
      # Overridden at runtime by the wrapper if a local photo is present.
      image = ./lockscreen-placeholder.svg;
      scaling = "fill";

      # Clock/date inside the indicator, which is kept visible while idle.
      clock = true;
      timestr = "%H:%M";
      datestr = "%a %d %b";
      indicator = true;
      indicator-radius = 120;
      indicator-thickness = 8;
      font = "JetBrainsMono Nerd Font";

      inside-color = "00000088";
      ring-color = "ffffff";
      key-hl-color = "88c0d0";
      line-color = "00000000";
      separator-color = "00000000";
      text-color = "ffffff";
    };
  };

  services.swayidle = {
    enable = true;
    events = {
      "before-sleep" = "${swaylock} -fF";
      "lock" = "${swaylock} -f";
    };
    timeouts = [
      {
        # Lock after 5 minutes of inactivity. -f daemonizes so swayidle
        # (running with -w) keeps processing the other timeouts while locked.
        timeout = 300;
        command = "${swaylock} -f";
      }
      {
        # 5 minutes after the lock screen appeared (10 minutes idle), turn
        # the outputs off. Input activity turns them back on without
        # suspending the machine.
        timeout = 600;
        command = "${swaymsg} \"output * power off\"";
        resumeCommand = "${swaymsg} \"output * power on\"";
      }
    ];
  };

  # Plasma's polkit-kde-agent only runs inside a Plasma session, so Sway needs
  # its own authentication agent.
  services.polkit-gnome.enable = true;
}
