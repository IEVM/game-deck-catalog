#!/usr/bin/env bash
# Packs the manifests in games/ into catalog.tar.gz, with its checksum in
# catalog.tar.gz.sha256, in the folder given: the files a release of the catalog has. The
# archive holds the manifests themselves, with no folder, and is the same byte for byte
# for the same manifests, so a release that changes no manifest is not needed.
#
# usage: build-catalog.sh <folder>
set -euo pipefail

out=$(realpath "$1")
mkdir -p "$out"
(
  cd games
  tar --create --format=ustar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner --mode=0644 \
    --file - -- *.yaml
) | gzip --no-name --best >"$out/catalog.tar.gz"
(cd "$out" && sha256sum catalog.tar.gz >catalog.tar.gz.sha256)
