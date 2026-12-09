# Implementation handoff

## Prompt to copy

Replace `both` with `e-ink` or `ad-skipping` if you only want one feature. This prompt asks the agent to produce an APK on your machine.

```text
Build me a Pocket Casts Android APK with both patch series from
https://github.com/pupontech/pocket-casts-patches.

Clone that repository and Automattic/pocket-casts-android side by side. In the
Android checkout, start a clean branch at the exact commit in UPSTREAM_BASE.
Run the patch repo's apply.sh with my choice. Use Git Bash on Windows. For both
series, apply E-Ink first and ad skipping second. If a patch conflicts, show me
the conflict and the base you used. Keep the checkout and patch history intact.

If I ask for a change, implement it in the Android checkout on the branch
that owns the feature. Use docs/implement.md in the patch repository to find
the code and verification steps. Keep the two series independently applicable.

Use the upstream Android Studio and SDK setup and the repository's Gradle
wrapper. Run spotlessCheck. If ad skipping is included, run
./gradlew :modules:services:repositories:testDebugUnitTest --tests '*adskipping*' --tests '*EpisodeDownloaderTest'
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

Read [UPSTREAM_BASE](../UPSTREAM_BASE) and [the apply instructions](../README.md#apply-the-patches). Create a clean Android worktree on that commit. Apply only the series you need for a feature change, then apply both in a separate worktree for the integration check. Record the base SHA and the applied commits before editing.

When porting to a newer upstream revision, first reproduce the pinned tree. Start another clean worktree at the requested revision and run `git am --3way` with the directories listed in the order below. Resolve conflicts against the newer upstream behavior. Save each feature as its own ordered series. Keep the pinned series available through the Git tag until the replacement passes the checks in step 4.

## 2. Find the code to change

**E-Ink.** Start with `ThemeSetting` and `Theme.ThemeType.E_INK` for selection, then inspect `ColorsEInk.kt` and `themes_eink.xml` for the palette. Preserve the stored theme value. Keep theme strings in `strings_eink.xml` and the Compose color hooks in the generated sections of `ThemeColor.kt`. If upstream changes that file, resolve the upstream side and rerun `python scripts/themes/apply_eink_theme_colors.py` from the Android root. A second run should produce identical content. Check player contrast, shelf, and chapter controls in both the E-Ink and ordinary themes.

**Playback and ad skipping.** `PlaybackManager` delegates to `AdSkipPlaybackController` in `modules/services/repositories/.../adskipping/`. Keep playback lifecycle changes in the controller and source resolution in `adskipping/minuspod/`. For UI, use `AdSkippingSettingsSection.kt` and `AdSkipStatusBanner.kt` with short calls from settings and the player. Put strings in `strings_ad_skipping.xml`. Keep the pre-existing chapter and player behavior intact for publisher audio.

**MinusPod source selection.** `MinusPodAudioResolver.resolveEpisodeAudio` is the shared lookup and probe. `AdSkipPlaybackController.applyMinusPodStreamOverride` selects a phone stream. Playback error handling in `PlaybackManager` can clear the override and retry the publisher once. Keep the original episode ID and the publisher URL available throughout that exchange.

**MinusPod downloads.** `DownloadEpisodeWorker` tries `MinusPodEpisodeDownload` before refreshing the publisher URL. Use the existing `EpisodeDownloader` for the transfer and publish the final filename only after success. Cancel or clean up a partial file on interruption and leave the episode eligible for the normal retry. Preserve the filename's source marker in `FileStorage` and `FixDownloadsWorker`. The controller and `AdSkipScanWorker` use that marker to bypass local analysis. Protect the publisher path when the MinusPod HTTP request fails, returns an unsupported enclosure, or redirects.

**Model packaging.** Use `modules/services/repositories/ad-skipping-models.gradle` for opt-in assets and checksums. Read [the model guide](playback-and-models.md#how-the-models-compared) before changing defaults. Keep the default build free of separately staged weights. Keep account or release configuration in the environment used for the build.

## 3. Export patches from Android commits

The E-Ink directory contains one self-contained patch. The ad-skipping order is base implementation, model documentation, MinusPod streams, asset setup, Kotlin 2.5 compatibility, then MinusPod-first downloads and stream retry. Apply E-Ink first when combining them.

Commit reviewed changes in the Android worktree. Export each feature from a linear branch that starts at the selected upstream base.

```bash
git format-patch --binary --full-index -o /path/to/exported-series "$base"..HEAD
```

Compare the export with the current series before replacing files. Keep public contents to patches, documentation, and synthetic test fixtures. Model checkpoints, real evaluation corpora, feed credentials, signing material and APKs belong in their own storage. Preserve the license and attribution files from the patched source. A new base requires an updated `UPSTREAM_BASE` and a fresh replay of every mode.

## 4. Verify what a fresh checkout can do

Run `apply.sh` on separate clean worktrees with `e-ink`, `ad-skipping`, and `both`. Each should finish with no pending `git am` and a clean `git diff --check`. In the combined Android checkout run the default checks without model assets. Use the matching Windows wrapper in a command shell.

```bash
./gradlew spotlessCheck \
  :app:compileDebugProdKotlin :automotive:compileDebugProdKotlin \
  :wear:compileDebugProdKotlin :tv:compileDebugProdKotlin

./gradlew :modules:services:repositories:testDebugUnitTest \
  --tests '*adskipping*' --tests '*EpisodeDownloaderTest'

./gradlew :app:assembleDebugProd
```

When model assets are available, repeat the focused tests with `-PsponsorHybridFast=true` and report which model parity tests actually ran. Use `aggregatedLintRelease` if the target merge requires lint across modules.

For a handset check, sign in through the email form and confirm a followed podcast or Up Next item appears from an existing Pocket Casts account. Then choose one processed episode and one episode missing from MinusPod. Stream both, then download both. Confirm the first uses the cut audio online and offline, and the second uses the publisher path. Interrupt an active MinusPod stream to check the one-time publisher retry. Reopen the app offline to verify the completed download retains its source. Confirm an old publisher download and an ordinary theme still behave as they did before the change.

Report the upstream base, series replay results, builds and tests actually run, and any handset paths still unverified. Include the public patch commit or tag so the next person can reproduce the same source.
