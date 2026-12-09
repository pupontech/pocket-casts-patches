# Pocket Casts Android patches

Apply an E-Ink theme, local ad skipping, or both to a clean Pocket Casts Android checkout. The ad-skipping series also supports using processed MinusPod audio in the original episode entry.

| Series | What it changes |
| --- | --- |
| [E-Ink](patches/e-ink) | Adds a grayscale theme, contrast overrides for player controls, and a script to regenerate the palette hooks after upstream theme changes. Adds no dependency. |
| [Ad skipping](patches/ad-skipping) | Adds playback controls and status, local analysis and optional classifiers, then MinusPod-first streams and downloads with publisher fallback. |

## Apply the patches

These commands use Bash, including Git Bash on Windows. Configure your Git commit identity, then run them from a parent directory where you can clone both repositories.

```bash
git clone https://github.com/pupontech/pocket-casts-patches.git
git clone https://github.com/Automattic/pocket-casts-android.git
cd pocket-casts-android
git switch -c local/patches "$(cat ../pocket-casts-patches/UPSTREAM_BASE)"
bash ../pocket-casts-patches/apply.sh both
```

Pass `e-ink` or `ad-skipping` to apply one series. Start each selection from the pinned base in [UPSTREAM_BASE](UPSTREAM_BASE). If Git stops on a conflict, inspect it with `git status` and `git am --show-current-patch=diff`. Run `git am --abort` to return to the start of that apply.

## Build

Set up the Android SDK and Gradle prerequisites from the [upstream build instructions](https://github.com/Automattic/pocket-casts-android/blob/b78c246fb2d0484b8aa0859cd98d508f41f9f91b/README.md#build-instructions). From the patched Android checkout, use the upstream debug build that points at production servers.

```bash
./gradlew :app:assembleDebugProd
```

Use `gradlew.bat` in a Windows command shell. Ad-skipping builds work with the default Gradle flags and no separately staged model weights. See [playback and models](docs/playback-and-models.md) for Hybrid Fast assets, setup, and benchmark figures.

Use the [implementation handoff](docs/implement.md) to port these changes to a newer upstream commit or modify a feature. The [change log](CHANGELOG.md) records the current patch series and what was verified.

The patches are derived from the [Pocket Casts Android fork](https://github.com/pupontech/pocket-casts-android). Pocket Casts Android source changes retain the [Mozilla Public License 2.0](LICENSE.md). Model licenses are recorded in the patched app's `modules/services/repositories/src/main/assets/licenses/`.
