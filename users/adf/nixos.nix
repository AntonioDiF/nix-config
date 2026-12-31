{ username, ... }: {
  sops.secrets.github-env = {
    format = "dotenv";
    sopsFile = ../../secrets/github.env;
    owner = username;
    mode = "0400";
  };

  users.users.adf = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 mypublickey adf@adf"
    ];
  };
}
