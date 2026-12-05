{
  description = "NixOS configuration of Antonio Diaz Flores";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hermes-agent.url = "github:NousResearch/hermes-agent";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    hermes-agent,
    home-manager,
    ...
  }: {
    nixosConfigurations = {
      zeus = let
          username = "adf";
          specialArgs = {inherit username;};
	in
          nixpkgs.lib.nixosSystem {
	    inherit specialArgs;
	    system = "x86_64-linux";

	    modules = [
	      hermes-agent.nixosModules.default
	      ./hosts/zeus
	      ./users/${username}/nixos.nix

              home-manager.nixosModules.home-manager
              {
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
		home-manager.backupFileExtension = "backup-${toString inputs.self.lastModifiedDate }";

                home-manager.extraSpecialArgs = inputs // specialArgs;
                home-manager.users.${username} = import ./users/${username}/home.nix;
              }
	    ];
	  };
    };
  };
}
