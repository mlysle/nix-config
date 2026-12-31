{
  description = "My NixOS system";
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    legacyfox = {
      url = "git+https://git.gir.st/LegacyFox.git";
      flake = false;
    };

    compose2nix = {
      url = "github:aksiksi/compose2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    typstar = {
      url = "github:arne314/typstar/dev";
      flake = false;
    };

    lastplace-nvim = {
      url = "github:nxhung2304/lastplace.nvim";
      flake = false;
    };

    nvim-eslint = {
      url = "github:esmuellert/nvim-eslint";
      flake = false;
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      jovian,
      home-manager,
      plasma-manager,
      legacyfox,
      nvf,
      agenix,
      compose2nix,
      nixos-hardware,
      ...
    }@inputs:
    {
      nixosConfigurations = {

        eihwaz = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            ./hosts/eihwaz/default.nix

            # ./jovian.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.max = import ./home;
            }
          ];
        };

        delirion = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };

          modules = [
            ./hosts/delirion/default.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = { inherit inputs; };
              home-manager.users.max = import ./home;
            }
            nixos-hardware.nixosModules.lenovo-thinkpad-e14-amd
          ];
        };
      };
    };
}
