{
  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
  };

  outputs =
    { self }:
    let
      inputs = import ./.tack // {
        inherit self;
      };
      inherit (inputs) nixpkgs;
      inherit (nixpkgs) lib;

      profile = {
        username = "evgenii";
        git = {
          name = "Evgenii Gorchakov";
          email = "evgorchakov@gmail.com";
        };
      };

      hosts = import ./hosts/inventory.nix;
      networkHosts = lib.filterAttrs (_: host: host ? address) hosts;
      deployHosts = lib.filterAttrs (_: host: host ? system) networkHosts;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      specialArgs = {
        inherit
          self
          inputs
          profile
          networkHosts
          deployHosts
          ;
      };

      pkgsFor = lib.genAttrs systems (
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        }
      );

      deployPkgsFor = lib.mapAttrs (
        _: pkgs:
        pkgs.appendOverlays [
          inputs.deploy-rs.overlays.default
          (_: prev: {
            deploy-rs = {
              inherit (pkgs) deploy-rs;
              inherit (prev.deploy-rs) lib;
            };
          })
        ]
      ) pkgsFor;

      mkHome =
        hostname: module:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = pkgsFor.${hosts.${hostname}.system};
          extraSpecialArgs = specialArgs // {
            inherit hostname;
          };
          modules = [ module ];
        };

    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      inherit systems;

      imports = [ ./modules/tooling.nix ];

      flake = {
        nixosConfigurations.t480s = lib.nixosSystem {
          inherit (hosts.t480s) system;
          inherit specialArgs;
          modules = [ ./hosts/t480s ];
        };

        darwinConfigurations.mbp = inputs.darwin.lib.darwinSystem {
          inherit (hosts.mbp) system;
          inherit specialArgs;
          modules = [ ./hosts/mbp ];
        };

        homeConfigurations = {
          "${profile.username}@mbp" = mkHome "mbp" ./hosts/mbp/home.nix;
          "${profile.username}@t480s" = mkHome "t480s" ./hosts/t480s/home.nix;
        }
        // lib.mapAttrs (name: _: mkHome name ./modules/home/server.nix) deployHosts;

        deploy.nodes = lib.mapAttrs (hostname: { system, group, ... }: {
          inherit hostname;
          groups = [ group ];
          sshUser = profile.username;
          remoteBuild = true;
          autoRollback = true;
          magicRollback = true;
          activationTimeout = 600;
          confirmTimeout = 60;
          sshOpts = [
            "-o"
            "BatchMode=yes"
            "-o"
            "ConnectTimeout=10"
            "-o"
            "ClearAllForwardings=yes"
            "-o"
            "ControlMaster=no"
            "-o"
            "ControlPath=none"
          ];

          profiles.home = {
            user = profile.username;
            path =
              deployPkgsFor.${system}.deploy-rs.lib.activate.home-manager
                self.homeConfigurations.${hostname};
          };
        }) deployHosts;
      };

      perSystem =
        { system, ... }:
        let
          pkgs = pkgsFor.${system};
        in
        {
          _module.args.pkgs = pkgs;

          packages = {
            iets = inputs.iets.packages.${system}.default;
          }
          // lib.optionalAttrs (system == "aarch64-darwin") {
            rerun-bin = pkgs.callPackage ./pkgs/rerun-bin.nix { };
          };

          checks = lib.optionalAttrs (system == "x86_64-linux") (
            deployPkgsFor.${system}.deploy-rs.lib.deployChecks self.deploy
          );
        };
    };
}
