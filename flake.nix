{
  description = "NixOS configuration of Antonio Diaz Flores";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    hermes-agent.url = "github:NousResearch/hermes-agent";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    hermes-agent,
    ...
  }: {
    nixosConfigurations = {
      zeus = let
          username = "adf";
          specialArgs = {inherit username;};
	in
          nixpkgs.lib.nixosSystem {
	     inherit specialArgs;

	    modules = [
	      hermes-agent.nixosModules.default
	      ./hosts/zeus
	    ];
	  };
    };
  };
}
