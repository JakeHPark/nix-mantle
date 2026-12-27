# Mantle for Nix

[Nix flake for Mantle](https://github.com/samclane/mantle), a desktop app for
discovering and controlling LIFX lights. The package and module were ported
from [Nixpkgs PR #595357](https://github.com/NixOS/nixpkgs/pull/595357).

On `x86_64-linux`, `mantle` builds the latest stable release and
`mantle-unstable` builds from a pinned commit on upstream's `main` branch.
Both install the same `mantle` command and desktop launcher. Choose one per
profile.

```sh
nix run github:JakeHPark/nix-mantle
nix run github:JakeHPark/nix-mantle#mantle-unstable
```

## NixOS module

Add `nix-mantle` to your flake inputs:

```nix
inputs.nix-mantle = {
  url = "github:JakeHPark/nix-mantle";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

In a NixOS module with `inputs` in scope:

```nix
{
  imports = [ inputs.nix-mantle.nixosModules.default ];
  programs.mantle.enable = true;
}
```

This installs the stable package and opens UDP port 56700 for LIFX discovery.
To use unstable, add the flake's overlay and select its package:

```nix
{
  nixpkgs.overlays = [ inputs.nix-mantle.overlays.default ];
  programs.mantle.package = pkgs.mantle-unstable;
}
```

The overlay also exposes both packages for direct installation. If you use
the overlay alone, configure the firewall separately if needed.

## Updates

GitHub Actions checks for a new release tag and a new commit on `main` every
30 minutes. The workflow also supports manual dispatch. To refresh both pins
locally, run `./update.sh` with Nix, Bash, curl, and jq available.

## License

The flake, module, and update tooling are licensed under the [MIT License](LICENSE).
Mantle and its dependencies are covered by their respective upstream licenses.
