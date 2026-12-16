{ config, pkgs, lib, ... }:
{
  programs.bash.enable = true;
  programs.bash.initExtra = ''
    if [ -f /run/secrets/nanocoder-env ]; then
      set -a
      source /run/secrets/nanocoder-env
      set +a
    fi
  '';

  home.packages = [ pkgs.nanocoder ];

  xdg.configFile."nanocoder/agents.config.json".text = builtins.toJSON {
    "$schema" = "https://raw.githubusercontent.com/Nano-Collective/nanocoder/main/schemas/agents.config.schema.json";

    nanocoder = {
      defaultMode = "auto-accept";
      defaultProfile = "deep";

      profiles = {
        fast  = { provider = "lightninja"; model = "adf-mini"; mode = "auto-accept"; };
        deep  = { provider = "lightninja"; model = "adf-main"; mode = "auto-accept"; };
        review = {
          provider = "lightninja"; model = "adf-main"; mode = "plan";
          disabledTools = [ "write_file" "string_replace" "diff_edit" "execute_bash" ];
        };
      };

      providers = [
        {
          name = "lightninja";
          baseUrl = "http://lightninja.tplinkdns.com:51513/v1";
          apiKey = "\${LIGHTNINJA_API_KEY}";
          models = [ "adf-main" "adf-mini" ];
          requestTimeout = 600000;
          contextWindow = 400000;
	  contextWindows = {
	    adf-main = 1000000;
	  };
        }
      ];
    };
  };
}

