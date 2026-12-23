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
  }: let
    # Nanocoder's flake does not ship source/subagents/built-in/*.md (the
    # loader resolves built-ins from source/, not dist/), so copy them in.
    # Also accept symlinks when loading agents: home-manager xdg.configFile
    # creates symlinks and the loader's entry.isFile() check skips them.
    mkNanocoder = system:
      inputs.nanocoder.packages.${system}.default.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          mkdir -p $out/lib/nanocoder/source/subagents
          cp -r source/subagents/built-in $out/lib/nanocoder/source/subagents/built-in
          substituteInPlace $out/lib/nanocoder/dist/subagents/subagent-loader.js \
            --replace-fail "!entry.isFile() || !entry.name.endsWith('.md')" "!(entry.isFile() || entry.isSymbolicLink()) || !entry.name.endsWith('.md')"
        '';
      });
  in {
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
                        nanocoder = mkNanocoder prev.stdenv.hostPlatform.system;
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
                        nanocoder = mkNanocoder prev.stdenv.hostPlatform.system;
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

