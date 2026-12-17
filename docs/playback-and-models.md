# Playback and models

## MinusPod audio

MinusPod is a standalone series (`patches/minuspod/`) for the [MinusPod server](https://github.com/pupontech/MinusPod) that supplies pre-cut ad-free audio without any local ad-skipping code. On a phone, open **Settings → Playback → MinusPod** and enter the base URL advertised by your MinusPod server and your feed key. **Test MinusPod connection** checks that the app can reach the feed. Play a processed episode and look for the **MinusPod** status in the player. The source series accepts HTTPS and allows HTTP for recognized local or private hosts.

The app keeps the Pocket Casts episode and selects the audio source when you stream or start a new download. The resolver finds the feed item, preserves the enclosure MIME type, and probes the audio with a ranged GET. The MinusPod media URL must stay on the configured origin. A missing item, an unavailable enclosure, or a rejected redirect leaves the publisher path in use. After playback starts, a MinusPod stream that fails with a media I/O error gets one publisher retry.

A completed MinusPod download has a `<episode-uuid>.minuspod.<ext>` filename. That marker survives app restarts and storage moves and lets the player keep using the cut timeline offline. MinusPod also provides its own transcripts and chapters, cached offline, without changing publisher chapters or the publisher transcript path. A publisher download already on the phone keeps its original audio until you delete it and download it again. A resume point or bookmark may land at a different place when you switch timelines.

When both the ad-skipping and MinusPod series are selected, the integration series (`patches/integration/`) suppresses the local ad classifiers for MinusPod cut audio and marks the scan source as `MINUS_POD`, so MinusPod audio bypasses local ad analysis. It also migrates the legacy MinusPod preferences into the standalone settings.

## Publisher audio

Local ad skipping can use sponsor chapters or timestamps in show notes before requesting inference. If the build has Hybrid Fast and a suitable transcript exists, Fast-BERT-Tiny scores windows and sends likely ad windows to Fast-MiniLM-6L. If a downloaded episode lacks a usable transcript, Hybrid Fast analyzes it with the SponsorSkipperNet audio model. An episode that falls back from MinusPod enters this same publisher path, subject to the local ad-skipping settings.

| Gradle property | Classifier and input | Model assets bundled |
| --- | --- | ---: |
| Default | Rules or an optional user-configured LLM on transcripts. Sherpa-ONNX can transcribe downloads on device after its ASR model is downloaded. | 0 MiB |
| `-PsponsorHybridFast=true` | Fast-BERT-Tiny and Fast-MiniLM-6L on transcripts, SponsorSkipperNet v1.1 on downloaded audio | 61.36 MiB |
| `-PsponsorSkipperV11=true` | SponsorSkipperNet v1.1 on downloaded audio | 34.59 MiB |
| `-PsponsorSieveD1080=true` | 7-layer ModernBERT INT8 on transcripts | 75.74 MiB |
| `-PsponsorSieveInt8=true` | 22-layer ModernBERT INT8 on transcripts | 147.08 MiB |

Set at most one bundling property. The asset verification tasks in `modules/services/repositories/ad-skipping-models.gradle` check filenames and SHA-256 values before packaging.

## Build Hybrid Fast

Start with a working default build. In the patched Android checkout, supply a model directory containing `fast-bert-tiny-v1/{model_int8.onnx,config.json}` and `fast-minilm-6l-v1/{model_int8.onnx,config.json,tokenizer.json}`. Use weights you are authorized to use that match the hashes in the Gradle asset checks. The SponsorSkipper preparation script fetches its pinned assets or accepts a local source directory via `--source-dir`.

```bash
python scripts/sponsorsieve/prepare_models.py --variant hybrid-fast --source-dir /path/to/model-store
python scripts/sponsorskipper/prepare_models.py
./gradlew :app:assembleDebugProd -PsponsorHybridFast=true
```

The Android checkout also has `docs/ad-skipping-models.md` with the full benchmark tables, asset hashes, and descriptions of the other model profiles.

## How the models compared

The text benchmarks use an Intel i7-12700K with two ONNX Runtime threads. CPU seconds per audio hour measure classifier work on transcripts. Playback startup, RSS fetches, audio downloads, and speech recognition have their own costs.

| Fast-model benchmark | CPU seconds per audio hour | Ad seconds found | Editorial audio removed per hour |
| --- | ---: | ---: | ---: |
| Fast-BERT-Tiny | 0.08 | 43.3% | 7.23 s |
| Fast-BERT-Mini | 1.41 | 68.1% | 27.13 s |
| Fast-MiniLM-4L | 2.37 | 74.7% | 24.82 s |
| Fast-MiniLM-6L | 3.76 | 80.0% | 27.57 s |
| Fast-BERT-Tiny → Fast-MiniLM-6L | 0.91 | 75.0% | 21.10 s |

Hybrid Fast uses the last row. The scout skipped 78.1% of second-stage windows in that run. The fast-model export lacked an episode manifest. A separate evaluation set for SponsorSieve contained 15 episodes, 58 labeled breaks and two ad-free controls. Its 7-layer and 22-layer INT8 classifiers used 16.12 and 62.24 CPU seconds per audio hour, respectively. The two exports leave cross-cohort accuracy comparisons unresolved. These figures also leave real phone wall-clock timing open.

For a model change, replay the same labeled episodes on both versions. Keep at least one ad-free control, compare ad-second recall and false-positive editorial seconds, and measure transcript and downloaded-audio routes separately on the target phone. Break out cold startup and warm inference in the report.
