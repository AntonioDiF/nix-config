{ username, ... }: {
  sops.secrets.nanocoder-env = {
    format = "dotenv";
    sopsFile = ../../secrets/mercury.env;
    owner = username;
    mode = "0400";
  };
}
