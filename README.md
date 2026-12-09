# Pocket Casts Android patches

Apply an E-Ink theme, local ad skipping, or both to a clean Pocket Casts Android checkout. The ad-skipping series also supports using processed MinusPod audio in the original episode entry.

This is an unofficial patch set. I vibe-coded all the changes in it with AI coding agents. The patches are here so you can read the changes, apply the ones you want, and build your own APK.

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

## Give this to a coding agent

Copy the [build prompt](docs/implement.md#prompt-to-copy) into your agent and choose which patches you want. The same guide covers porting to a newer upstream commit and changing a feature. See the [change log](CHANGELOG.md) for what was verified.

## License

The Android patches use the same [Mozilla Public License 2.0](LICENSE.md) as the official Pocket Casts Android source. Model licenses are recorded separately in the patched app's `modules/services/repositories/src/main/assets/licenses/`. [Official Pocket Casts Android license](https://github.com/Automattic/pocket-casts-android/blob/main/LICENSE.md)
