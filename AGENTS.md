# Working with these patches

- Apply, port, or revise a series using [the implementation handoff](docs/implement.md). It identifies the exact base, feature boundaries, and checks.
- For changes to source selection, ad detection, or model packaging, read [the playback and model guide](docs/playback-and-models.md).
- Generate patches from reviewed Android commits with `git format-patch --binary --full-index`. Keep the checkout used to generate them outside this repository.
