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
      zeus =
        nixpkgs.lib.nixosSystem {
	  modules = [
	    ./hosts/zeus
	  ];
	};
    };
  };
}
