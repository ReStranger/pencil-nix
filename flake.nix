{
  description = "Nix flake for the Pencil desktop application";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };
        pencil = pkgs.callPackage ./default.nix { };
      in
      {
        packages.default = pencil;
        packages.pencil = pencil;

        apps.default = {
          type = "app";
          program = "${pencil}/bin/pencil";
        };
      }
    );
}
