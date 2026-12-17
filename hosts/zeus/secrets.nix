{ username, ... }: {
  sops.secrets.hermes-env = {
    format = "dotenv";
    sopsFile = ../../secrets/zeus.env;
  };
}
