{ config, pkgs, ... }: {
  services.hermes-agent = {
    enable = true;
    backend.mode = "dashboard";
    backend.port = 9119;
    settings = {
      model = {
        default = "adf-main";
        base_url = "http://192.168.0.19:51513/v1";
	provider = "custom";
	key_env = "LIGHTNINJA_API_KEY";
	api_key = "";
      };
      providers = {
        lightninja = {
          base_url = "http://192.168.0.19:51513/v1";
	  key_env = "LIGHTNINJA_API_KEY";
	  api_key = "";
          transport = "chat_completions";
	};
      };
      platforms = {
        telegram = {
	  extra = {
	    status_indicator = true;
	    status_online = "🟢 Online";
	    status_offline = "🔴 Offline";
	  };
	};
      };
    };
    environmentFiles = [ "/var/lib/hermes/env" ];
    extraDependencyGroups = [ "matrix" ];
    addToSystemPackages = true;
  };
}
