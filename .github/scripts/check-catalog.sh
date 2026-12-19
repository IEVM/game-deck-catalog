#!/usr/bin/env bash
# Checks the catalog as GameDeck reads it, with the newest release of GameDeck: that games/
# holds only manifests, each named for the game it is for, that each matches that
# release's JSON Schema, and that the release reads every one of them, with its own
# --check-catalog, in its image, once gh has checked that GameDeck's workflow built it.
#
# usage: check-catalog.sh
#   Needs check-jsonschema, Docker, and gh with a token (GH_TOKEN).
set -euo pipefail

gamedeck=IEVM/game-deck
image=ghcr.io/ievm/game-deck
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() {
  echo "::error::$1"
  exit 1
}

# Only manifests: no other files, no folders, no links.
others=$(find games -mindepth 1 ! \( -type f -name '*.yaml' \))
[ -z "$others" ] || fail "games/ holds only manifests, .yaml files, not: $others"
manifests=$(cd games && find . -name '*.yaml' | sed 's|^\./||; s|\.yaml$||' | sort)
[ -n "$manifests" ] || fail "games/ holds no manifests."

release=$(gh release view --repo "$gamedeck" --json tagName --jq .tagName)
echo "Checking with GameDeck $release."

# The fields, against the schema of that release.
curl --fail --silent --show-error --location --output "$work/schema.json" \
  "https://raw.githubusercontent.com/$gamedeck/$release/schemas/game-manifest.schema.json"
check-jsonschema --schemafile "$work/schema.json" games/*.yaml

# Everything else, as the panel reads it: plain YAML, one manifest for each game.
docker pull --quiet "$image:$release" >/dev/null
gh attestation verify "oci://$image:$release" --repo "$gamedeck" >/dev/null \
  || fail "GameDeck's workflow did not build $image:$release."
read=$(docker run --rm --network none --read-only --cap-drop ALL --security-opt no-new-privileges \
  --volume "$PWD/games:/catalog:ro" "$image:$release" --check-catalog /catalog 2>&1) \
  || fail "GameDeck $release does not read the catalog: $read"
echo "$read"

# Each manifest is named for its game, so a game's file is easy to find, and a change to
# a game is a change to its file.
games=$(sed -n 's/^  .* (\([a-z0-9-]*\))$/\1/p' <<<"$read" | sort)
[ "$games" = "$manifests" ] \
  || fail "Each manifest is named for its game, as <id>.yaml. The games are: $(paste -s -d " " <<<"$games"); the files: $(paste -s -d " " <<<"$manifests")."
