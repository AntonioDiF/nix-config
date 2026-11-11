{
  description = "NixOS configuration of Antonio Diaz Flores";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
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
	      ./hosts/zeus
	    ];
	  };
    };
  };
}
