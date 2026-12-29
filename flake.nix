{
  description = "RafaelFM - fast native file manager with working Linux drag and drop";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs { inherit system; }));
    in
    {
      packages = forAllSystems (pkgs:
        let
          rafaelfm = pkgs.callPackage ./nix/package.nix { };
        in
        {
          inherit rafaelfm;
          default = rafaelfm;
        });

      apps = forAllSystems (pkgs:
        let
          rafaelfm = pkgs.callPackage ./nix/package.nix { };
        in
        {
          default = {
            type = "app";
            program = "${rafaelfm}/bin/rafaelfm";
          };
        });

      overlays.default = final: prev: {
        rafaelfm = final.callPackage ./nix/package.nix { };
      };
    };
}
