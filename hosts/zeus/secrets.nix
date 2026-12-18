{ username, ... }: {
  sops.secrets.hermes-env = {
    format = "dotenv";
    sopsFile = ../../secrets/zeus.env;
  };

  sops.secrets.nanocoder-env = {
    format = "dotenv";
    sopsFile = ../../secrets/zeus.nanocoder.env;
    owner = username;
    mode = "0400";
  };
}
