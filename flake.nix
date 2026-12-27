{
  description = "Stable and unstable Mantle packages and NixOS module";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    mantle-stable-src = {
      url = "github:samclane/mantle?ref=refs/tags/0.0.22";
      flake = false;
    };
    mantle-unstable-src = {
      url = "github:samclane/mantle/main";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      mantle-stable-src,
      mantle-unstable-src,
      ...
    }:
    let
      overlay = final: _: {
        mantle = final.callPackage ./package.nix { src = mantle-stable-src; };
        mantle-unstable = final.callPackage ./package.nix {
          src = mantle-unstable-src;
          unstable = true;
        };
      };
    in
    {
      overlays.default = overlay;
      nixosModules.default = import ./module.nix { inherit overlay; };

      packages.x86_64-linux =
        let
          pkgs = import nixpkgs {
            system = "x86_64-linux";
            overlays = [ overlay ];
          };
        in
        {
          inherit (pkgs) mantle mantle-unstable;
          default = pkgs.mantle;
        };
    };
}
