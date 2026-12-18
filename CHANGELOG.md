# Patch changes

## 2026-12-18

- Updated the pinned upstream base to `9df54158` and refreshed the ad-skipping `Feature.kt` context for the upstream `MEDIA_ACTION_BOOKMARK` flag, so the patch series stays clean on current upstream `main`.

## 2026-12-16

- Split the patch set into three independently applicable series: `patches/e-ink/`, `patches/ad-skipping/`, and `patches/minuspod/`, plus the optional `patches/integration/` glue that is applied only when both `ad-skipping` and `minuspod` are selected.
- `ad-skipping` is now pure local ad skipping (Hybrid Fast, battery optimizations, hardening, DAI gap handling, Kotlin 2.5 compatibility, and docs) with zero MinusPod code, strings, or settings.
- `minuspod` is a standalone five-patch series covering preferences and resolver, transcripts and chapters with offline caching, playback controller with downloads and independent settings, thin upstream hooks, and unit tests. It carries `strings_minuspod.xml` and no ad-skipping code.
- The integration series wires the two together from the daily-driver glue: `isMinusPodCutAudioActive` suppression, `AdSkipScanSource.MINUS_POD`, `strings_fork_integration.xml`, the `AdSkipScanWorker` `.minuspod` skip, `EpisodeTranscriptAdSource` `preferMinusPod = false`, a legacy preferences migration helper, and integration unit tests.
- `apply.sh` now accepts a multi-set command line (`--skip-base-check` plus `e-ink`, `ad-skipping`, `minuspod`, `both`, or `all`), with `both` = `e-ink ad-skipping` and `all` = `e-ink ad-skipping minuspod`. The canonical order is `e-ink` → `ad-skipping` → `minuspod` → `integration` when both.
- Added the automated [patch compatibility workflow](.github/workflows/patch-compat-check.yml): a strict job replays all seven combinations on the pinned base and asserts clean `git diff --check` and isolation, and a diagnostic job reports replay status against latest upstream `main`.

All seven combinations (`e-ink`, `ad-skipping`, `minuspod`, `both`, `e-ink minuspod`, `ad-skipping minuspod`, `all`) replayed on the pinned base with `git am --3way` and zero manual conflict resolution. Each finished with a clean `git diff --check`, and the standalone trees showed no cross-contamination between the ad-skipping and MinusPod series.

## 2026-12-09

- Added the standalone E-Ink patch and the six-patch ad-skipping series pinned to upstream `b78c246fb`.
- MinusPod now supplies matching phone streams and new downloads when configured. Missing or failed MinusPod media falls back to the publisher. Playback from completed MinusPod downloads bypasses local ad analysis and uses the cut timeline.
- D1080 training accepts explicit input paths for the teacher model, corpus, holdout review, and cache. Each is required when running that training script.

The public files replayed on the pinned base as E-Ink only, ad skipping only, and both. Each mode passed the whitespace check. The combined Android source matches the tested replay tree apart from the training script's argument defaults. On that tree, `spotlessCheck` and Kotlin compilation for phone, Automotive, Wear OS, and TV passed. On the stable fork build, the Hybrid Fast test suite passed 185 focused tests with 12 skipped. Live handset playback and download timing remain unmeasured.
