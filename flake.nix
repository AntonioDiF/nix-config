{
  description = "NixOS configuration of Antonio Diaz Flores";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixos-hardware.url = "github:nixos/nixos-hardware/master";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hermes-agent.url = "github:NousResearch/hermes-agent";
    nanocoder = {
      url = "github:Nano-Collective/nanocoder";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    arkenfox-nixos = {
      url = "github:dwarfmaster/arkenfox-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim/nixos-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    nixos-hardware,
    hermes-agent,
    home-manager,
    sops-nix,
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
	          {
                    nixpkgs.overlays = [
                      (final: prev: {
                        nanocoder = inputs.nanocoder.packages.${prev.stdenv.hostPlatform.system}.default;
                      })
                    ];
                  }
	      hermes-agent.nixosModules.default
	      ./hosts/zeus
	      ./users/${username}/nixos.nix
              sops-nix.nixosModules.sops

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
      mercury = let
          username = "adf";
          specialArgs = {inherit username;};
	in
          nixpkgs.lib.nixosSystem {
	    inherit specialArgs;
	    system = "x86_64-linux";

	    modules = [
	          {
                    nixpkgs.overlays = [
                      (final: prev: {
                        nanocoder = inputs.nanocoder.packages.${prev.stdenv.hostPlatform.system}.default;
                      })
                    ];
                  }
	      ./hosts/mercury
	      ./users/${username}/nixos.nix
              nixos-hardware.nixosModules.framework-intel-core-ultra-series3
              sops-nix.nixosModules.sops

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

