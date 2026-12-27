#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

headers=(-H 'Accept: application/vnd.github+json')
if [[ -n ${GH_TOKEN:-} ]]; then
  headers+=(-H "Authorization: Bearer $GH_TOKEN")
fi

tag=$(curl --fail --silent --show-error --location --retry 3 --max-time 30 \
  "${headers[@]}" https://api.github.com/repos/samclane/mantle/releases/latest |
  jq -er '.tag_name | select(test("^v?[0-9]+[.][0-9]+[.][0-9]+$"))')

sed -Ei "s|(github:samclane/mantle[?]ref=refs/tags/)[^\"]+|\1${tag}|" flake.nix
nix flake update mantle-stable-src mantle-unstable-src
