{ config, pkgs, lib, ... }:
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

  # Structured keybindings: the single source of truth for both the sway
  # config and the wlr-which-key cheatsheet. `desc` sits next to the command it
  # describes, so changing a command can no longer desync its cheatsheet label.
  # `locked` entries need the --locked flag (so they still work on the lock
  # screen), which the keybindings attrset cannot express, so they are emitted
  # as raw `bindsym --locked` lines.
  bindingSpecs = [
    {
      key = "${modifier}+Shift+p";
      action = "exec ${lib.getExe powerProfileMenu}";
      desc = "power profile menu";
    }
    {
      key = "${modifier}+Escape";
      action = "exec ${lib.getExe pkgs.swaylock}";
      desc = "lock screen";
    }
    {
      key = "${modifier}+Shift+slash";
      action = "exec ${lib.getExe cheatsheetMenu}";
      desc = "keybinding cheatsheet";
      # Do not list the cheatsheet's own binding inside the cheatsheet.
      hideInCheatsheet = true;
    }
    {
      # Override the default exit binding to use -B (no terminal): swaynag
      # otherwise tries to run the action in $TERMINAL, which is unset here.
      key = "${modifier}+Shift+e";
      action = "exec swaynag -t warning -m 'You pressed the exit shortcut. Do you really want to exit sway? This will end your Wayland session.' -B 'Yes, exit sway' 'swaymsg exit'";
      desc = "exit sway";
    }
    {
      key = "XF86AudioMute";
      action = "exec ${pactl} set-sink-mute @DEFAULT_SINK@ toggle";
      desc = "mute toggle";
      locked = true;
    }
    {
      key = "XF86AudioLowerVolume";
      action = "exec ${pactl} set-sink-volume @DEFAULT_SINK@ -5%";
      desc = "volume down";
      locked = true;
    }
    {
      key = "XF86AudioRaiseVolume";
      action = "exec ${pactl} set-sink-volume @DEFAULT_SINK@ +5%";
      desc = "volume up";
      locked = true;
    }
    {
      key = "XF86AudioMicMute";
      action = "exec ${pactl} set-source-mute @DEFAULT_SOURCE@ toggle";
      desc = "mic mute";
      locked = true;
    }
    {
      key = "XF86AudioPlay";
      action = "exec ${playerctl} play-pause";
      desc = "play/pause";
      locked = true;
    }
    {
      key = "XF86AudioPause";
      action = "exec ${playerctl} play-pause";
      desc = "play/pause";
      locked = true;
    }
    {
      key = "XF86AudioPrev";
      action = "exec ${playerctl} previous";
      desc = "previous track";
      locked = true;
    }
    {
      key = "XF86AudioNext";
      action = "exec ${playerctl} next";
      desc = "next track";
      locked = true;
    }
    {
      key = "XF86AudioStop";
      action = "exec ${playerctl} stop";
      desc = "stop";
      locked = true;
    }
    {
      key = "XF86MonBrightnessDown";
      action = "exec ${brightnessctl} set 5%-";
      desc = "brightness down";
      locked = true;
    }
    {
      key = "XF86MonBrightnessUp";
      action = "exec ${brightnessctl} set 5%+";
      desc = "brightness up";
      locked = true;
    }
    {
      key = "Print";
      action = "exec ${grim}";
      desc = "screenshot";
    }
  ];

  # Human labels for the cheatsheet. Explicit `desc` from bindingSpecs wins;
  # the entries here relabel Home Manager's default exec bindings, whose raw
  # action is a store path.
  descriptions =
    {
      "${modifier}+Return" = "terminal";
      "${modifier}+d" = "app launcher";
    }
    // lib.listToAttrs (map (b: {
      name = b.key;
      value = b.desc;
    }) bindingSpecs);

  # wlr-which-key has no Shift modifier, so Shift combos are encoded as the
  # shifted keysym (Mod4+Shift+p -> Mod4+P). Combos whose shifted keysym is
  # unchanged (arrows, space) or unsafe as Pango markup (& < >) are folded into
  # the unshifted entry's description instead.
  shiftMap = {
    "1" = "!";
    "2" = "@";
    "3" = "#";
    "4" = "$";
    "5" = "%";
    "6" = "^";
    "7" = "&";
    "8" = "*";
    "9" = "(";
    "0" = ")";
    minus = "_";
    equal = "+";
    slash = "?";
    comma = "<";
    period = ">";
    semicolon = ":";
    apostrophe = "\"";
    grave = "~";
    bracketleft = "{";
    bracketright = "}";
    backslash = "|";
  };
  shifted =
    k:
    shiftMap.${k}
      or (if builtins.match "^[a-z]$" k != null then lib.toUpper k else k);
  markupSafe = s: !(lib.hasInfix "&" s || lib.hasInfix "<" s || lib.hasInfix ">" s);
  markupEscape = lib.replaceStrings ["&" "<" ">"] ["&amp;" "&lt;" "&gt;"];

  wkKey = combo:
    let
      parts = lib.splitString "+" combo;
      key = lib.last parts;
      mods = lib.init parts;
    in
    if builtins.elem "Shift" mods
    then
      let
        sk = shifted key;
        newKey = if markupSafe sk then sk else key;
      in
      lib.concatStringsSep "+" (builtins.filter (m: m != "Shift") mods ++ [newKey])
    else combo;

  isShift = combo: builtins.elem "Shift" (lib.splitString "+" combo);

  updateAt = i: f: xs:
    lib.take i xs ++ [(f (lib.elemAt xs i))] ++ lib.drop (i + 1) xs;

  # Fold entries that map to the same wlr-which-key key by appending the Shift
  # variant's description to the unshifted entry.
  foldEntries = entries:
    let
      sorted = lib.sort (a: b: !a.shift && b.shift) entries;
      step = acc: e:
        if acc.idx ? ${e.wk}
        then
          acc
          // {
            list = updateAt acc.idx.${e.wk}
              (x: x // { desc = x.desc + " (Shift: " + e.desc + ")"; })
              acc.list;
          }
        else
          acc
          // {
            idx = acc.idx // { ${e.wk} = builtins.length acc.list; };
            list = acc.list ++ [e];
          };
    in
    (builtins.foldl' step {
      list = [];
      idx = {};
    }
    sorted).list;

  # Fallback label for an unannotated binding: the basename of the executable
  # for `exec <path> …` actions, otherwise the raw sway action.
  execLabel = action:
    let
      argv = lib.splitString " " action;
    in
    if lib.hasPrefix "exec " action && builtins.length argv > 1
    then baseNameOf (lib.elemAt argv 1)
    else action;

  descFor = key: action: descriptions.${key} or (execLabel action);

  normalizeDesc = d:
    lib.replaceStrings
    ["move container to workspace number " "workspace number "]
    ["move to workspace " "workspace "]
    d;

  # Build the wlr-which-key menu entries from the merged keybindings. Only
  # Mod4 bindings are shown; the cheatsheet's own binding is hidden.
  cheatsheetEntries = keybindings:
    let
      hiddenKeys = map (b: b.key) (builtins.filter (b: b.hideInCheatsheet or false) bindingSpecs);
      # `null` disables a binding in Home Manager; skip it entirely.
      combos = builtins.filter (k:
        keybindings.${k} != null
        && builtins.elem "Mod4" (lib.splitString "+" k)
        && !(builtins.elem k hiddenKeys)
      ) (builtins.attrNames keybindings);
      entries = map (k: {
        wk = wkKey k;
        shift = isShift k;
        desc = normalizeDesc (descFor k keybindings.${k});
        cmd = "swaymsg " + lib.escapeShellArg keybindings.${k};
      }) combos;
    in
    foldEntries entries;

  mkCheatsheetYaml = entries:
    let
      menu = lib.concatMapStringsSep "\n" (e:
        "  - key: " + builtins.toJSON e.wk
        + "\n    desc: " + builtins.toJSON (markupEscape e.desc)
        + "\n    cmd: " + builtins.toJSON e.cmd
      ) entries;
    in ''
      font: JetBrainsMono Nerd Font 12
      background: "#1e1e2ed0"
      color: "#cdd6f4"
      border: "#89b4fa"
      separator: " ➜ "
      border_width: 2
      corner_r: 10
      padding: 15
      anchor: center
      inhibit_compositor_keyboard_shortcuts: true
      auto_kbd_layout: true
      rows_per_column: 20
      menu:
      ${menu}
    '';

  # The cheatsheet is generated at build time from the merged keybindings
  # (Home Manager defaults + our overrides), so it always matches the config.
  cheatsheetYaml = pkgs.writeText "sway-cheatsheet.yaml" (
    mkCheatsheetYaml (cheatsheetEntries config.wayland.windowManager.sway.config.keybindings)
  );

  # The wrapper references a fixed runtime path rather than the YAML store
  # path, so the keybinding that launches it does not depend on the merged
  # keybindings (which would be an evaluation cycle).
  cheatsheetConfigPath = "${config.xdg.configHome}/sway/cheatsheet.yaml";

  cheatsheetMenu = pkgs.writeShellApplication {
    name = "sway-cheatsheet";
    runtimeInputs = with pkgs; [wlr-which-key];
    text = ''
      exec wlr-which-key ${lib.escapeShellArg cheatsheetConfigPath}
    '';
  };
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
      keybindings = lib.mkOptionDefault (
        lib.listToAttrs (map (b: {
            name = b.key;
            value = b.action;
          })
          (builtins.filter (b: !(b.locked or false)) bindingSpecs))
      );

      startup = [];
    };

    # Hardware media/brightness/screenshot keys that need the --locked flag.
    extraConfig = lib.concatStringsSep "\n" (
      map (b: "bindsym --locked ${b.key} ${b.action}")
      (builtins.filter (b: b.locked or false) bindingSpecs)
    );
  };

  xdg.configFile."sway/cheatsheet.yaml".source = cheatsheetYaml;

  programs.foot.enable = true;
  programs.fuzzel.enable = true;

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings.mainBar = {
      layer = "top";
      position = "top";
      height = 28;
      modules-left = ["sway/workspaces" "sway/mode"];
      modules-center = ["sway/window"];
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
