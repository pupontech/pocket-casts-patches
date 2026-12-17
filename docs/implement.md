# Implementation handoff

## Prompt to copy

Replace the patch selection with the series you want (`e-ink`, `ad-skipping`, `minuspod`, `both`, or `all`). This prompt asks the agent to produce an APK on your machine.

```text
Build me a Pocket Casts Android APK with the patch series I choose from
https://github.com/pupontech/pocket-casts-patches.

Clone that repository and Automattic/pocket-casts-android side by side. In the
Android checkout, start a clean branch at the exact commit in UPSTREAM_BASE.
Run the patch repo's apply.sh with my choice (e-ink, ad-skipping, minuspod,
both, or all). Use Git Bash on Windows. The canonical order is E-Ink, then
ad skipping, then MinusPod, then the integration glue when both are selected.
If a patch conflicts, show me the conflict and the base you used. Keep the
checkout and patch history intact.

If I ask for a change, implement it in the Android checkout on the branch
that owns the feature. Use docs/implement.md in the patch repository to find
the code and verification steps. Keep the three series independently
applicable: ad-skipping stays free of MinusPod code and strings, minuspod
stays free of ad-skipping code, and the integration glue only touches the
cross-feature seams.

Use the upstream Android Studio and SDK setup and the repository's Gradle
wrapper. Run spotlessCheck. If ad skipping is included, run
./gradlew :modules:services:repositories:testDebugUnitTest --tests '*adskipping*' --tests '*EpisodeDownloaderTest'
If MinusPod is included, run the '*minuspod*' tests under the same module.
Build with :app:assembleDebugProd and the default model flags unless I provide
the weights for Hybrid Fast. Use gradlew.bat and double quotes around the test
patterns in a Windows command shell.

Keep the upstream email/password sign-in and production sync configuration.
The build should use debugProd and its separate .debug package. Leave Google
sign-in unconfigured. I will enter my Pocket Casts password on the phone.

Find the APK under app/build/outputs/apk/debugProd. Check its package ID and
verify its APK signature with the Android SDK's apksigner. Give me the absolute
APK path, the upstream commit, the patches applied, and the test results. If
you cannot verify account sync on a handset, say so in the handoff.
```

## 1. Reproduce the feature you are changing

Read [UPSTREAM_BASE](../UPSTREAM_BASE) and [the apply instructions](../README.md#apply-the-patches). Create a clean Android worktree on that commit. Apply only the series you need for a feature change, then apply the full `all` selection in a separate worktree for the integration check. Record the base SHA and the applied commits before editing.

The four series live in separate directories and must stay independently applicable:

- `patches/e-ink/` — the standalone E-Ink theme.
- `patches/ad-skipping/` — local ad skipping only. No MinusPod code, strings, or settings.
- `patches/minuspod/` — standalone MinusPod streaming, downloads, transcripts, chapters, and offline caching for the [MinusPod](https://github.com/pupontech/MinusPod) server. No ad-skipping code.
- `patches/integration/` — cross-feature glue applied only when both `ad-skipping` and `minuspod` are selected.

When porting to a newer upstream revision, first reproduce the pinned tree. Start another clean worktree at the requested revision and run `bash apply.sh --skip-base-check` with each selection. Resolve conflicts against the newer upstream behavior. Save each feature as its own ordered series. Keep the pinned series available through the Git tag until the replacement passes the checks in step 4.

## 2. Find the code to change

**E-Ink.** Start with `ThemeSetting` and `Theme.ThemeType.E_INK` for selection, then inspect `ColorsEInk.kt` and `themes_eink.xml` for the palette. Preserve the stored theme value. Keep theme strings in `strings_eink.xml` and the Compose color hooks in the generated sections of `ThemeColor.kt`. If upstream changes that file, resolve the upstream side and rerun `python scripts/themes/apply_eink_theme_colors.py` from the Android root. A second run should produce identical content. Check player contrast, shelf, and chapter controls in both the E-Ink and ordinary themes.

**Playback and ad skipping.** `PlaybackManager` delegates to `AdSkipPlaybackController` in `modules/services/repositories/.../adskipping/`. Keep playback lifecycle changes in the controller and source resolution in `adskipping/`. For UI, use `AdSkippingSettingsSection.kt` and `AdSkipStatusBanner.kt` with short calls from settings and the player. Put strings in `strings_ad_skipping.xml`. Keep the pre-existing chapter and player behavior intact for publisher audio.

**MinusPod.** `MinusPodAudioResolver.resolveEpisodeAudio` is the shared lookup and probe. `MinusPodPlaybackController` selects a phone stream and records the cut timeline. Playback error handling in `PlaybackManager` can clear the override and retry the publisher once. Keep the original episode ID and the publisher URL available throughout that exchange. `DownloadEpisodeWorker` tries `MinusPodEpisodeDownload` before refreshing the publisher URL, and the completed filename's `.minuspod` marker survives restarts so `AdSkipScanWorker` can bypass local analysis. MinusPod UI and strings live in `MinusPodSettingsSection.kt` and `strings_minuspod.xml`; keep them separate from the ad-skipping UI and strings.

**Model packaging.** Use `modules/services/repositories/ad-skipping-models.gradle` for opt-in assets and checksums. Read [the model guide](playback-and-models.md#how-the-models-compared) before changing defaults. Keep the default build free of separately staged weights. Keep account or release configuration in the environment used for the build.

## 3. Export patches from Android commits

The E-Ink directory contains one self-contained patch. The MinusPod directory contains five ordered patches: preferences and resolver, transcript and chapter providers with offline caching, playback controller with downloads and settings, thin upstream hooks, and unit tests. The ad-skipping directory contains the pure local ad-skipping series. The integration directory contains the single cross-feature glue patch.

Commit reviewed changes in the Android worktree. Export each feature from a linear branch that starts at the selected upstream base.

```bash
git format-patch --binary --full-index -N -o /path/to/exported-series "$base"..HEAD
```

Use `-N` so subjects stay plain `[PATCH]` lines rather than `[PATCH n/m]`. Compare the export with the current series before replacing files. Keep public contents to patches, documentation, and synthetic test fixtures. Model checkpoints, real evaluation corpora, feed credentials, signing material and APKs belong in their own storage. Preserve the license and attribution files from the patched source. A new base requires an updated `UPSTREAM_BASE` and a fresh replay of every mode.

## 4. Verify what a fresh checkout can do

Run `apply.sh` on separate clean worktrees for all seven selections: `e-ink`, `ad-skipping`, `minuspod`, `both`, `e-ink minuspod`, `ad-skipping minuspod`, and `all`. Each should finish with no pending `git am` and a clean `git diff --check`. Confirm the standalone `ad-skipping` tree has no MinusPod references under `modules/` and the standalone `minuspod` tree has no ad-skipping references under `modules/`. The [patch compatibility workflow](../.github/workflows/patch-compat-check.yml) automates this replay on the pinned base plus a weekly diagnostic against upstream `main`.

In the combined Android checkout run the default checks without model assets. Use the matching Windows wrapper in a command shell.

```bash
./gradlew spotlessCheck \
  :app:compileDebugProdKotlin :automotive:compileDebugProdKotlin \
  :wear:compileDebugProdKotlin :tv:compileDebugProdKotlin

./gradlew :modules:services:repositories:testDebugUnitTest \
  --tests '*adskipping*' --tests '*minuspod*' --tests '*EpisodeDownloaderTest'

./gradlew :app:assembleDebugProd
```

When model assets are available, repeat the focused tests with `-PsponsorHybridFast=true` and report which model parity tests actually ran. Use `aggregatedLintRelease` if the target merge requires lint across modules.

For a handset check, sign in through the email form and confirm a followed podcast or Up Next item appears from an existing Pocket Casts account. Then choose one processed episode and one episode missing from MinusPod. Stream both, then download both. Confirm the first uses the cut audio online and offline, and the second uses the publisher path. Interrupt an active MinusPod stream to check the one-time publisher retry. Reopen the app offline to verify the completed download retains its source. Confirm an old publisher download and an ordinary theme still behave as they did before the change.

Report the upstream base, series replay results, builds and tests actually run, and any handset paths still unverified. Include the public patch commit or tag so the next person can reproduce the same source.
