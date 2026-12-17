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
	  allow_from = [ "761170204" "1612588034" ];
	  home_channel = {
	    platform = "telegram";
	    chat_id = "761170204";
	    name = "Home";
	  };
	  extra = {
	    status_indicator = true;
	    status_online = "🟢 Online";
	    status_offline = "🔴 Offline";
	  };
	};
        matrix = {
	  allowed_users = [ "@lightninja1607:matrix.org" "@myrosandrade:matrix.org" ];
	  e2ee_mode = "required";
	  home_channel = {
	    platform = "matrix";
	    chat_id = "!nRIRLitU5lrGD0vnXaCetuH1l_uMI7orITZyHuoelag:matrix.org";
	    name = "Home";
	  };
	};
      };
    };
    # Non-secret setting that Hermes' env bridge overwrites when absent from
    # the environment, so it must be provided as an env var rather than via
    # settings.platforms.matrix.homeserver.
    environment = {
      MATRIX_HOMESERVER = "https://matrix.org";
    };
    environmentFiles = [ config.sops.secrets.hermes-env.path ];
    extraDependencyGroups = [ "matrix" ];
    addToSystemPackages = true;
  };
}
