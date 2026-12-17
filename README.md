# Pocket Casts Android patches

[![Patch compatibility check](https://github.com/pupontech/pocket-casts-patches/actions/workflows/patch-compat-check.yml/badge.svg)](https://github.com/pupontech/pocket-casts-patches/actions/workflows/patch-compat-check.yml)

Apply an E-Ink theme, local ad skipping, and standalone MinusPod audio to a clean Pocket Casts Android checkout. Each series applies on its own; a fourth integration series wires ad skipping and MinusPod together when you select both.

This is an unofficial patch set. I vibe-coded all the changes in it with AI coding agents. The patches are here so you can read the changes, apply the ones you want, and build your own APK.

| Series | What it changes |
| --- | --- |
| [E-Ink](patches/e-ink) | Adds a grayscale theme, contrast overrides for player controls, and a script to regenerate the palette hooks after upstream theme changes. Adds no dependency. |
| [Ad skipping](patches/ad-skipping) | Local analysis and optional classifiers with playback controls and status. Pure local ad skipping; no MinusPod code or strings. |
| [MinusPod](patches/minuspod) | Standalone MinusPod audio streaming and downloads, transcripts, chapters, offline caching, and its own settings and strings. Pure MinusPod; no ad-skipping code. |
| [Integration](patches/integration) | Glue applied only when both ad skipping and MinusPod are selected, so the two series cooperate. |

## Standalone MinusPod quick-start

`patches/minuspod/` is fully standalone: zero ad-skipping or E-Ink dependencies. To build an APK with only MinusPod, clone both repositories, start a branch at the pinned base, and apply the single series:

```bash
git clone https://github.com/pupontech/pocket-casts-patches.git && git clone https://github.com/Automattic/pocket-casts-android.git
cd pocket-casts-android && git switch -c local/minuspod "$(cat ../pocket-casts-patches/UPSTREAM_BASE)"
bash ../pocket-casts-patches/apply.sh minuspod
```

Then [build the APK](#build-your-own-apk) and enter your server's base URL and feed key in **Settings → Playback → MinusPod** ([MinusPod audio](docs/playback-and-models.md#minuspod-audio)). The server itself lives at [MinusPod](https://github.com/pupontech/MinusPod).

## Apply the patches

These commands use Bash, including Git Bash on Windows. Configure your Git commit identity, then run them from a parent directory where you can clone both repositories.

```bash
git clone https://github.com/pupontech/pocket-casts-patches.git
git clone https://github.com/Automattic/pocket-casts-android.git
cd pocket-casts-android
git switch -c local/patches "$(cat ../pocket-casts-patches/UPSTREAM_BASE)"
bash ../pocket-casts-patches/apply.sh all
```

`apply.sh` accepts a single set or several:

```bash
bash /path/to/apply.sh e-ink            # E-Ink theme only
bash /path/to/apply.sh ad-skipping      # local ad skipping only
bash /path/to/apply.sh minuspod         # MinusPod only
bash /path/to/apply.sh both             # e-ink + ad-skipping
bash /path/to/apply.sh e-ink minuspod   # e-ink + MinusPod
bash /path/to/apply.sh ad-skipping minuspod   # both, plus integration glue
bash /path/to/apply.sh all              # e-ink + ad-skipping + MinusPod + integration
```

`both` is an alias for `e-ink ad-skipping`; `all` is an alias for `e-ink ad-skipping minuspod`. The canonical order is always `e-ink` → `ad-skipping` → `minuspod`, with the integration series appended only when both `ad-skipping` and `minuspod` are selected. By default `apply.sh` refuses to run unless `HEAD` is the pinned commit in [UPSTREAM_BASE](UPSTREAM_BASE); pass `--skip-base-check` to replay against a different upstream revision (the compatibility workflow uses this).

Start each selection from the pinned base. If Git stops on a conflict, inspect it with `git status` and `git am --show-current-patch=diff`. Run `git am --abort` to return to the start of that apply.

## Build your own APK

Open the patched Android checkout in Android Studio and install the SDK components it requests. Use the project's Gradle wrapper to build `debugProd`, the variant that connects to Pocket Casts' production servers. [Upstream Android build instructions](https://github.com/Automattic/pocket-casts-android/blob/b78c246fb2d0484b8aa0859cd98d508f41f9f91b/README.md#build-instructions)

```bash
./gradlew :app:assembleDebugProd
```

In Windows PowerShell, run `.\gradlew.bat :app:assembleDebugProd`. Find the APK in `app/build/outputs/apk/debugProd/`, normally as `app-debugProd.apk`. If the filename differs, check `output-metadata.json` in the same directory. Copy the APK to your phone and open it to install. The debug package can sit alongside the Play Store app and has its own app storage. To update your own build in place, keep the same signing key.

Start with the default flags. They need no separately staged model weights. For a Hybrid Fast build, follow the [model setup and build commands](docs/playback-and-models.md#build-hybrid-fast).

## Sign in and sync

Open **Profile → Sign In** and use your Pocket Casts email address and password. After you sign in, the `debugProd` build uses Pocket Casts' production servers for the normal account sync, including followed podcasts, Up Next, and playback progress. [What Pocket Casts syncs](https://support.pocketcasts.com/knowledge-base/pocket-casts-sync/)

The default self-built APK has no Google sign-in client ID, so **Continue with Google** is unavailable. A Gmail address can still be used in the email form with your Pocket Casts password.

## Upstream compatibility

The [patch compatibility workflow](.github/workflows/patch-compat-check.yml) runs two jobs on every push, pull request, and weekly schedule:

- **Replay on pinned base** replays all seven combinations (`e-ink`, `ad-skipping`, `minuspod`, `both`, `e-ink minuspod`, `ad-skipping minuspod`, `all`) against the commit in [UPSTREAM_BASE](UPSTREAM_BASE) and asserts a clean `git diff --check` plus series isolation.
- **Compatibility with upstream main (diagnostic)** replays each series against the latest `Automattic/pocket-casts-android` `main` and writes a compatibility table to the run summary.

See [the change log](CHANGELOG.md) for what was verified.

## Give this to a coding agent

Copy the [build prompt](docs/implement.md#prompt-to-copy) into your agent and choose which patches you want. The same guide covers porting to a newer upstream commit and changing a feature.

## License

The Android patches use the same [Mozilla Public License 2.0](LICENSE.md) as the official Pocket Casts Android source. Model licenses are recorded separately in the patched app's `modules/services/repositories/src/main/assets/licenses/`. [Official Pocket Casts Android license](https://github.com/Automattic/pocket-casts-android/blob/main/LICENSE.md)
