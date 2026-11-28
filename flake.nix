{
  description = "FinanzQuest website (static SvelteKit landing page) and its NixOS module";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    {
      # Production deployment on a NixOS server (see docs/ci-cd.md)
      nixosModules.default = import ./nix/module.nix;
      nixosModules.finanzquest-website = import ./nix/module.nix;

      # VM test of the module: nix build .#checks.x86_64-linux.module
      checks.x86_64-linux.module = import ./nix/vm-test.nix {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        module = ./nix/module.nix;
      };
    };
}
