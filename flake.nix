{
  description = "A simple NixOS flake";
  inputs = {
    bennu.url = "github:nsjsv/Bennu/stable"; # release candidates: github:nsjsv/Bennu/preview
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/x86_64-linux";
    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    quickshell = {
      url = "git+https://git.outfoxxed.me/outfoxxed/quickshell"; # add ?ref=<tag> to track a tag
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    rust-overlay,
    neovim-nightly-overlay,
    home-manager,
    nur,
    nixos-wsl,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    overlays = [
      rust-overlay.overlays.default
      neovim-nightly-overlay.overlays.default
    ];

    nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs;};
      modules = [
        home-manager.nixosModules.home-manager
        nur.modules.nixos.default
        ./configuration.nix
        {nixpkgs.overlays = overlays;}
      ];
    };

    wsl = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs;};
      modules = [
        nixos-wsl.nixosModules.default
        home-manager.nixosModules.home-manager
        ./modules/shared.nix
        ./hosts/wsl
        {nixpkgs.overlays = overlays;}
      ];
    };
  in {
    nixosConfigurations = {inherit nixos wsl;};

    checks.${system} = {
      nixos = nixos.config.system.build.toplevel;
      wsl = wsl.config.system.build.toplevel;
    };
  };
}
