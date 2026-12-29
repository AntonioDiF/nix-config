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

  # jq program that turns the live Sway config into a wlr-which-key menu.
  # wlr-which-key has no Shift modifier, so Shift combos are encoded as the
  # shifted keysym (Mod4+Shift+p -> Mod4+P). Combos whose keysym does not
  # change with Shift (arrows, space) are folded into the unshifted entry's
  # description.
  cheatsheetJq = pkgs.writeText "sway-cheatsheet.jq" ''
    def shiftmap: {
      "1": "!", "2": "@", "3": "#", "4": "$", "5": "%",
      "6": "^", "7": "&", "8": "*", "9": "(", "0": ")",
      "minus": "_", "equal": "+", "slash": "?",
      "comma": "<", "period": ">", "semicolon": ":",
      "apostrophe": "\"", "grave": "~",
      "bracketleft": "{", "bracketright": "}", "backslash": "|"
    };
    def shifted:
      shiftmap[.] // (if test("^[a-z]$") then ascii_upcase else . end);
    # wlr-which-key draws keys and descriptions as Pango markup, so & < > must
    # not reach it in a key label. Those shifted keys are folded into the
    # unshifted entry instead of being encoded as a separate key.
    def markupSafe: test("[&<>]") | not;
    def wkkey:
      split("+") as $p
      | ($p[-1]) as $k
      | ($p[:-1]) as $mods
      | if ($mods | index("Shift")) != null then
          (($k | shifted) as $sk
           | (($mods | map(select(. != "Shift")))
              + [ (if ($sk | markupSafe) then $sk else $k end) ]))
        else $p end
      | join("+");
    def isShift: test("(^|\\+)Shift(\\+|$)");
    def markupEscape: gsub("&"; "&amp;") | gsub("<"; "&lt;") | gsub(">"; "&gt;");
    def exeOf:
      if startswith("exec ") then (split(" ")[1] | split("/") | last)
      else null end;
    def descOf:
      (exeOf) as $exe
      | if $exe == "foot" then "terminal"
        elif $exe == "fuzzel" then "app launcher"
        elif $exe == "power-profile-menu" then "power profile menu"
        elif $exe == "swaynag" then "exit sway"
        elif $exe == "swaylock" then "lock screen"
        elif $exe == "grim" then "screenshot"
        elif $exe == "pactl" then
          (if contains("set-sink-mute") then "mute toggle"
           elif contains("set-source-mute") then "mic mute"
           elif contains("+5%") then "volume up"
           elif contains("-5%") then "volume down"
           else "volume" end)
        elif $exe == "brightnessctl" then
          (if contains("5%+") then "brightness up"
           elif contains("5%-") then "brightness down"
           else "brightness" end)
        elif $exe == "playerctl" then
          (if contains("play-pause") then "play/pause"
           elif contains("previous") then "previous track"
           elif contains("next") then "next track"
           elif contains("stop") then "stop"
           else "media" end)
        elif $exe != null then $exe
        else . end;
    split("\n")
    | map(select(test("^bindsym ")))
    | map(sub("^bindsym +"; "") | sub("^--[A-Za-z-]+ +"; ""))
    | map(capture("^(?<combo>[^ ]+) +(?<action>.*)$"))
    | map(select(.combo | test("(^|\\+)Mod4(\\+|$)")))
    | map({
        wk: (.combo | wkkey),
        shift: (.combo | isShift),
        desc: (.action | descOf
          | sub("^workspace number "; "workspace ")
          | sub("^move container to workspace number "; "move to workspace ")),
        cmd: ("swaymsg " + (.action | @sh))
      })
    | map(select(.wk != "Mod4+?"))
    | sort_by(.shift)
    | reduce .[] as $e ({list: [], idx: {}};
        if .idx[$e.wk] != null then
          .list[.idx[$e.wk]].desc += " (Shift: " + $e.desc + ")"
        else
          .idx[$e.wk] = (.list | length)
          | .list += [$e]
        end)
    | .list
    | (
        "font: JetBrainsMono Nerd Font 12\n"
        + "background: \"#1e1e2ed0\"\n"
        + "color: \"#cdd6f4\"\n"
        + "border: \"#89b4fa\"\n"
        + "separator: \" ➜ \"\n"
        + "border_width: 2\n"
        + "corner_r: 10\n"
        + "padding: 15\n"
        + "anchor: center\n"
        + "inhibit_compositor_keyboard_shortcuts: true\n"
        + "auto_kbd_layout: true\n"
        + "rows_per_column: 20\n"
        + "menu:\n"
        + ([.[] | "  - key: " + (.wk | @json)
          + "\n    desc: " + (.desc | markupEscape | @json)
          + "\n    cmd: " + (.cmd | @json)] | join("\n"))
        + "\n"
      )
  '';

  # Interactive keybinding cheatsheet (wlr-which-key) generated from the live
  # Sway config, so it always reflects the bindings Sway actually loaded.
  cheatsheetMenu = pkgs.writeShellApplication {
    name = "sway-cheatsheet";
    runtimeInputs = with pkgs; [
      sway-unwrapped
      jq
      coreutils
      wlr-which-key
    ];
    text = ''
      config="$(mktemp --suffix=.yaml)"
      trap 'rm -f "$config"' EXIT
      swaymsg -t get_config \
        | jq -r '.config' \
        | jq -R -s -r -f ${cheatsheetJq} > "$config"
      wlr-which-key "$config"
    '';
  };

  # Absolute paths for the media/brightness/screenshot bindings below.
  pactl = lib.getExe' pkgs.pulseaudio "pactl";
  playerctl = lib.getExe pkgs.playerctl;
  brightnessctl = lib.getExe pkgs.brightnessctl;
  grim = lib.getExe pkgs.grim;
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
        "${modifier}+Escape" = "exec ${lib.getExe pkgs.swaylock}";
        "${modifier}+Shift+slash" = "exec ${lib.getExe cheatsheetMenu}";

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

  programs.swaylock.enable = true;

  services.swayidle = {
    enable = true;
    events = {
      "before-sleep" = "${lib.getExe pkgs.swaylock} -fF";
      "lock" = lib.getExe pkgs.swaylock;
    };
    timeouts = [
      {
        timeout = 300;
        command = lib.getExe pkgs.swaylock;
      }
    ];
  };

  # Plasma's polkit-kde-agent only runs inside a Plasma session, so Sway needs
  # its own authentication agent.
  services.polkit-gnome.enable = true;
}
