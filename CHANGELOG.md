# Patch changes

## 2026-12-09

- Added the standalone E-Ink patch and the six-patch ad-skipping series pinned to upstream `b78c246fb`.
- MinusPod now supplies matching phone streams and new downloads when configured. Missing or failed MinusPod media falls back to the publisher. Playback from completed MinusPod downloads bypasses local ad analysis and uses the cut timeline.
- D1080 training accepts explicit input paths for the teacher model, corpus, holdout review, and cache. Each is required when running that training script.

The public files replayed on the pinned base as E-Ink only, ad skipping only, and both. Each mode passed the whitespace check. The combined Android source matches the tested replay tree apart from the training script's argument defaults. On that tree, `spotlessCheck` and Kotlin compilation for phone, Automotive, Wear OS, and TV passed. On the stable fork build, the Hybrid Fast test suite passed 185 focused tests with 12 skipped. Live handset playback and download timing remain unmeasured.
