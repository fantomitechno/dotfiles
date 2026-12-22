{
  description = "fantomitechno's Nix config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri-float-sticky = {
      url = "github:probeldev/niri-float-sticky?ref=v0.0.8";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix4vscode = {
      url = "github:nix-community/nix4vscode";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    activate-linux = {
      url = "github:Kljunas2/activate-linux";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    winapps = {
      url = "github:winapps-org/winapps";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:AlvaroParker/helium-nix";
      inputs.nixpkgs.follows = "unstable";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "unstable";
        home-manager.follows = "";
      };
    };

    # Homelab inputs

    copyparty = {
      url = "github:9001/copyparty?ref=v1.20.28";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko?ref=v1.13.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      copyparty,
      unstable,
      ...
    }:
    let
      dotfileFolder = "/home/fantomitechno/dotfiles";
      flakes = self;

      pkg-unstable = import unstable {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };

      commonSystem =
        hostname:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit hostname;
            inherit dotfileFolder;
            inherit flakes;
            inherit pkg-unstable;
          };
          modules = [
            ./hosts
            ./hosts/${hostname}
            home-manager.nixosModules.home-manager
            copyparty.nixosModules.default
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = {
                  inherit hostname;
                  inherit dotfileFolder;
                  inherit flakes;
                  inherit pkg-unstable;
                };
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        fantomitechno-laptop = commonSystem "laptop";
        fantomitechno-desktop = commonSystem "desktop";
        fantomitechno-msi = commonSystem "msi";
        fantomitechno-box = commonSystem "box";

        # Servers
        Conseil = commonSystem "Conseil";
        fant0mib0t = commonSystem "fant0mib0t";

        # Installer
        # nix build --no-link --print-out-paths ".#installer"
        installer = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            ./modules/installer.nix
          ];
        };

      };
      installer = self.outputs.nixosConfigurations.installer.config.system.build.isoImage;
    };
}
