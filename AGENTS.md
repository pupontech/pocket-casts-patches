# Working with these patches

- The repository keeps four series, each independently applicable: `patches/e-ink/`, `patches/ad-skipping/`, `patches/minuspod/`, and the optional `patches/integration/` glue. Apply, port, or revise a series using [the implementation handoff](docs/implement.md). It identifies the exact base, feature boundaries, and checks.
- `ad-skipping` must stay free of MinusPod code, strings, and settings. `minuspod` must stay free of ad-skipping code. `integration` is applied only when both are selected.
- The canonical application order is `e-ink` → `ad-skipping` → `minuspod` → `integration` (when both). `apply.sh` encodes this order and the `--skip-base-check` escape hatch.
- For changes to source selection, ad detection, or model packaging, read [the playback and model guide](docs/playback-and-models.md).
- Generate patches from reviewed Android commits with `git format-patch --binary --full-index -N`. Keep the checkout used to generate them outside this repository.
- Before replacing a series, replay every combination (`e-ink`, `ad-skipping`, `minuspod`, `both`, `e-ink minuspod`, `ad-skipping minuspod`, `all`) on the pinned base and confirm `git am --3way` finishes without conflict and `git diff --check` is clean.
- The [compatibility workflow](.github/workflows/patch-compat-check.yml) replays all combinations on every push and pull request. Do not hand-edit a series without re-running it.
