---
name: Instrument Focus / Stems for YouTube — browser stem separation (SHIPPED)
description: Browser stem-separation product (repo instrument-focus, extension "Stems for YouTube"): six-stem htdemucs-6s on the user's own WebGPU; AMO live v0.1.0 since 2026-10-22, Chrome Web Store listing rejected 2026-10-27 for keyword spam and awaiting a text-only resubmit. Measured numbers, store state, hardware walls, and the local Mac checkout. Trigger — stems, instrument focus, Stems for YouTube, YouTube separation, demucs, WebGPU, stem player, Chrome Web Store, AMO.
type: project
status: ACTIVE — AMO live v0.1.0; Chrome listing resubmit open (owner dashboard).
---

# Instrument Focus / Stems for YouTube

Repository: https://github.com/typosbro/instrument-focus — public, MIT code, no audio in git.
Local checkout: `/Users/typosbro/Documents/private/stems` (cloned 2026-10-27; HEAD `8231495` on 2026-10-29 read — JIT separation from the playhead and inverse STFT moved to JS, merged PR #1 2026-10-27).

## What it is

A finished mix is one stereo file, so you cannot turn the drums up: EQ moves frequency, not
instruments. This separates the mix into the six stems htdemucs_6s knows — drums, bass, other,
vocals, guitar, piano — then plays them back so one can be pushed forward and the rest pulled
back. Nothing is re-recorded, nothing is uploaded.

- `extension/` — Chrome MV3 and Firefox MV3. Separates the current YouTube song on the user's GPU
  (ONNX Runtime Web 1.31 + WebGPU), caches six int16 stems in extension-origin IndexedDB keyed by
  video id, plays them in sync with the video. No server, no upload, no analytics.
- `web/src/build_offline.py` + `web/src/mixer.es5.js` — one self-contained HTML page per song.
- `engine/build_song.py` and `engine/server/` — batch link-to-page pipeline; `engine/webgpu/` — the
  float64-to-float32 ONNX rewrite and the WebGPU spike.

The model is non-causal with a fixed 7.8 s window and 25 percent overlap, so separation is one pass
(about a minute), then instant replay. It is not live monitoring.

## Measured (receipts in the repo)

Chrome 154, Linux x86_64, RTX 4060 Laptop, real YouTube song 3:32 (`extension/README.md:20-48`):
- click to ready 64.2 s; 1.397 s per 7.8 s window; compute RTF 0.179; end-to-end RTF 0.284
- cache reload to playing 0.29 s; cache 224.6 MB (about 1.06 MB per second of music)
- Chrome process-tree RSS about 6.45 GB after separation; settled drift 0 ms; seek, pause, tab
  switch and rate change survive

Firefox 157.0.1, Linux, headful (`docs/firefox-submission.md:5-6`): 213 s of audio separated in
67.6 s, playback drift -7 ms, cached replay 1 ms.

Batch pipeline, CPU only, 271 s song (`README.md:58-61`): resolve 2.6 s, download 3.9 s, separate
77.7 s, measure 0.9 s, render 38.5 s; total 141.7 s, 26 MB page.

## Store state (read 2026-10-27)

- AMO: LIVE. https://addons.mozilla.org/en-US/firefox/addon/stems-for-youtube/ — v0.1.0, 129.23 MB,
  last updated 2026-10-22, developer Azizbek, 0 reviews. The listing text still carries the
  comma-separated part list; AMO accepted it.
- Chrome Web Store: item `olnifboggoicaddocjndcingckajpihb`. Listing text rejected 2026-10-27 as
  keyword spam ("Yellow Argon"); the package was not rejected. Fix committed and pushed in
  `ee6c969` (`docs/chrome-submission.md:108-141`): the comma enumeration is gone from the detailed
  description and the rejection plus dashboard steps are recorded. Owner action: paste the
  rewritten detailed description in the Developer Dashboard and resubmit; a listing-text change
  needs no new package. Recommendation in the doc is resubmit, not appeal. Public Chrome listing
  page was not readable on 2026-10-27 — published state [unverified].

## Limits that make or break it

- WebGPU is required; no WASM fallback, because the 258 MB fp32 model exceeds the wasm32 heap.
  Headless Chrome has no WebGPU — test headful (Xvfb plus Vulkan flags on Linux).
- About 7 GB free memory; a 16 GB Apple Silicon or dGPU laptop is the realistic minimum.
- Six stems is the model ceiling; "other" is a bucket. Separation is a best guess, not multitrack.
- YouTube coupling: audio URLs come from the internal VISIONOS player client; if that changes,
  separation breaks. The innertube key in `src/host.js` is YouTube's public web-client constant,
  not a credential.
- DRM (Spotify) cannot be captured. Rate changes stay in sync but pitch-shift the stems.

## Distribution decision still open

The Chrome package bundles a 241 MiB fp32 model (about 325 MB package); AMO ships four 32.7 MB
parts. Options recorded in `extension/README.md:160-171`: bundle the 136 MB fp16 model (needs a
WebGPU accuracy and latency pass), host the model as a versioned static asset (adds a dependency to
a no-server design), or accept the large package. No decision.

## Local Mac checkout — what is not there

`extension/models/` and `extension/vendor/` are gitignored and absent (about 400 MB). To run:
`./scripts/fetch_assets.sh`, then load unpacked. The e2e tests under `extension/test/` are
Linux/Xvfb-shaped and were not run on this Mac (arm64, macOS 26.6.2; Chrome installed, Firefox not;
demucs not installed). `.build/src/` and `.build/ff/` are the committed AMO reproducible-source
payload, not junk — do not clean them.

## Pointers

- Batch report: `engine/server/REPORT.md`. WebGPU spike report: `engine/webgpu/REPORT.md`.
- Store copy: `docs/amo-listing.txt`, `docs/chrome-submission.md`, `docs/privacy-policy.md`,
  `docs/source-submission.md`.
- Credits: Demucs and HTDemucs-6s by Meta AI (MIT); ONNX export by StemSplitio (MIT); ONNX Runtime
  Web vendored.
