# GameDeck catalog

The games [GameDeck](https://github.com/IEVM/game-deck) knows: one manifest for each game, which says how the game's server keeps its data, so the panel can find its world, update the game, and back it up.

## The games

| Game | Manifest | Updated from the panel | Backed up while it runs | Players let in from the panel |
| --- | --- | --- | --- | --- |
| Enshrouded | [`games/enshrouded.yaml`](games/enshrouded.yaml) | Yes | No: stopped, then started again | No |
| Minecraft | [`games/minecraft.yaml`](games/minecraft.yaml) | Yes, with `VERSION=LATEST` | Yes, over RCON, on the [`gamedeck_games` network](https://github.com/IEVM/game-deck/blob/main/docs/deployment.md#letting-the-panel-reach-game-servers) | Yes: those its [whitelist](https://github.com/IEVM/game-deck/blob/main/docs/game-manifests.md#letting-players-in) turned away, over RCON |

A manifest describes what to do only in the steps GameDeck knows. It never names a container, an image setting or a folder of the host, so a catalog cannot make the panel do more than the panel already may. GameDeck's [manifest guide](https://github.com/IEVM/game-deck/blob/main/docs/game-manifests.md) explains the fields.

## Adding or changing a game

Each game is one file in `games/`, named for its id: `games/<id>.yaml`. Nothing else goes in that folder.

Every pull request is checked with the newest release of GameDeck:

- each manifest against the [JSON Schema](https://github.com/IEVM/game-deck/blob/main/schemas/game-manifest.schema.json) of that release, with [check-jsonschema](https://github.com/python-jsonschema/check-jsonschema);
- the folder by that release itself, with `--check-catalog`, which reads it exactly as the panel does, in the release's image, once `gh` has checked that GameDeck's workflow built it;
- each file's name against its game's id.

So a manifest that the newest GameDeck cannot read, such as one written for a schema it does not know yet, cannot be merged. To check locally, with Docker:

```sh
docker run --rm --network none -v "$PWD/games:/catalog:ro" ghcr.io/ievm/game-deck:latest --check-catalog /catalog
```

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/), with subjects of at most 72 characters.

## Releases

Every change merged into `main` that changes a manifest is a release, named for the day and its number on that day, such as `2026.12.20.1`. A release has:

- `catalog.tar.gz`: the manifests, with no folder, the same byte for byte for the same manifests;
- `catalog.tar.gz.sha256`: its checksum;
- an attestation that this repository's workflow built the archive: `gh attestation verify catalog.tar.gz --repo IEVM/game-deck-catalog`.

GameDeck asks for the newest release, downloads it, and checks its size, its checksum and every manifest in it. It uses a new release only once its owner has seen which games it adds, removes and changes, and how, and has agreed.

## License

[AGPL-3.0-or-later](LICENSE), as GameDeck.
