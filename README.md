<p align="center">
  <img src="docs/branding/readme-header.png" alt="Waffle: reads aloud, stays on your device" width="100%">
</p>

# Waffle

**Reads aloud. Stays on your device.** Waffle is a client-side TTS app: it reads
text and websites aloud using **Kokoro 82M** or the small **KittenTTS nano**, fully
on device, with no server and no account. (*glowing-waffle*; the app id is `com.luenwarneke.waffle`.)

<p align="center">
  <img src="docs/branding/screenshots/web-phone-light.png" alt="Waffle on a phone, light theme" width="260">
  &nbsp;
  <img src="docs/branding/screenshots/web-phone-dark.png" alt="Waffle on a phone, dark theme" width="260">
</p>

> Kitten is native-only (Android/iOS/macOS). The web engine keeps speaking with Kokoro through kokoro-js, where the model picker is hidden rather than faked.

## Platforms

- **Web**: Kokoro 82M via kokoro-js, on WebGPU when available and WASM otherwise. Open the app in a browser and use the text field. The text field's **Acceleration** dropdown overrides the execution backend (`Auto`, `GPU (WebGPU)`, `CPU (WASM)`) — pick CPU if WebGPU output sounds garbled on your machine.
- **Android / iOS / macOS**: Kokoro 82M or KittenTTS nano via Sherpa-ONNX. The selected model is **downloaded on first run** instead of being bundled (~350 MB for Kokoro, ~25 MB for Kitten), so the app itself stays small; the **Model** dropdown switches between them and the setup card names the one that is missing. Includes a **Web Reader** tab to load a URL and read extracted text aloud.

On every platform **Save WAV** writes the current text (or the Web Reader page) to a
single 24 kHz WAV file: a download on web, the Downloads folder on desktop, and
the system share sheet on Android and iOS. See [Saving audio](#saving-audio).

## Saving audio

**Save WAV** next to Play writes the current text (or the Web Reader page) to
one file:

- **Web**: the bytes become a Blob and the browser downloads them
  (`downloadWav()` in `web/tts_bridge.js`).
- **macOS / Windows / Linux**: the `Downloads` folder. The macOS sandbox needs
  `com.apple.security.files.downloads.read-write` in `macos/Runner/*.entitlements`.
- **Android / iOS**: the system share sheet. Neither platform lets an app write
  to a shared, user-visible folder without a picker — on Android
  `getDownloadsDirectory()` resolves to
  `/storage/emulated/0/Android/data/<package>/files/Download`, which no file
  manager or USB transfer shows (issue #17). The share sheet keeps the choice
  with the user: Files, Drive, a chat, a mounted drive…

Multi-sentence input and whole Web Reader pages become a single WAV: both
platforms render sentence chunks and join them with a short pause. Native builds
reuse the chunks playback already rendered and only synthesize what was not
played yet, so the file matches what you heard; web renders the text again
(#64). Nothing is written until Save is pressed, and the confirmation names the
file and where it went.

## Setup

1. **Flutter**  
   Install [Flutter](https://docs.flutter.dev/get-started/install) and ensure `flutter doctor` passes.

2. **Dependencies**  
   From the project root:

   ```bash
   flutter pub get
   ```

3. **Native (Android/iOS/macOS) – speech model**  
   Nothing to do: the first run shows a *Voice model needed* card and downloads
   the selected model (Kokoro 82M, ~350 MB, or the much smaller Kitten nano,
   ~25 MB) into the app's support directory, where it stays put. The download is
   checksum-verified and only the files the engine reads are kept. Switching
   models in the **Model** dropdown downloads that model the same way, so both
   can be installed side by side.

   For an **offline development build**, stage the files instead and the app
   imports them without downloading. Kokoro's files go into `assets/tts/`,
   Kitten's into `assets/tts_kitten/`; both are described by
   `lib/tts/tts_models.dart`:

   - Kokoro: `model.onnx`, `tokens.txt`, `voices.bin`, `lexicon-us-en.txt`, `espeak-ng-data.zip`
   - Kitten: `model.fp16.onnx`, `tokens.txt`, `voices.bin`, `espeak-ng-data.zip`
   - `espeak-ng-data.zip` is the espeak-ng phonemizer data, zipped because Flutter assets are not recursive; the app extracts it on first run.

   **Linux / macOS:**

   ```bash
   scripts/download_tts_model.sh        # assets/tts/
   scripts/download_tts_model.sh kitten # assets/tts_kitten/
   ```

   **Windows (PowerShell):**

   ```powershell
   .\scripts\download_tts_model.ps1
   .\scripts\download_tts_model.ps1 kitten
   ```

   The script downloads the matching sherpa-onnx release ([kokoro-multi-lang-v1_0](https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-multi-lang-v1_0.tar.bz2), [kitten-nano-en-v0_2-fp16](https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kitten-nano-en-v0_2-fp16.tar.bz2)) and stages the files above. Then re-add the directory to `pubspec.yaml` under `flutter:` (`assets: [assets/tts/]` or `assets: [assets/tts_kitten/]`) — it is deliberately absent, so without that line the files are ignored (and, importantly, not copied into `build/web`).

   Point a build at other archives with `--dart-define=KOKORO_MODEL_URL=… --dart-define=KOKORO_MODEL_SHA256=…` or `KITTEN_MODEL_URL` / `KITTEN_MODEL_SHA256`.

## Run

1. **Web** (no model download needed; Kokoro loads in-browser):

   ```bash
   flutter pub get
   flutter run -d chrome
   ```

   Or build: `flutter build web` and serve `build/web`.

   **Docker / home server:** `docker compose up --build` serves the release
   web build on <http://localhost:8099>. The multi-arch image
   `ghcr.io/luen/glowing-waffle-web` is published by the Web image workflow;
   see [`docs/web-deployment.md`](docs/web-deployment.md) for Odroid and
   Cloudflare tunnel notes (`waffle.luenwarneke.com` → `:8099`).

2. **Android** (downloads the model on first run):

   ```bash
   flutter pub get
   flutter run -d android
   ```

   Release builds are **arm64-v8a only**: the models are CPU-bound, so 32-bit
   phones and x86 emulators are not realistic targets (issue #40).
   `android/app/build.gradle.kts` drops the other ABI folders under
   `packaging`, and the release workflow builds with:

   ```bash
   flutter build apk --release --target-platform android-arm64
   flutter build appbundle --release --target-platform android-arm64
   ```

   That produces one ~44 MB APK with the plain `versionCode` (instead of the
   126 MB universal APK), and the workflow asserts the APK contains only
   `arm64-v8a`. `flutter run` on an x86_64 emulator no longer works — use a
   physical device.

3. **iOS**  

   ```bash
   flutter pub get
   flutter run -d ios
   ```

4. **macOS**  

   ```bash
   flutter pub get
   flutter run -d macos
   ```

## Signing release builds

Android release builds are **debug-signed** unless an upload key is configured,
so `flutter run --release` works on a fresh checkout but the artifact cannot be
published. Give Gradle the key in `android/key.properties` (git-ignored):

```properties
storeFile=/absolute/path/to/upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

or through the equivalent environment variables (`ANDROID_KEYSTORE_PATH`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`). The
release workflow uses the environment form: it writes `android/key.properties`
from the `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` secrets, prints the signing
certificate, and stays debug-signed (with a log line saying so) when the
secrets are absent.

With a `PLAY_SERVICE_ACCOUNT_JSON` secret as well, a GitHub Release published
by a person (or a manual run of *Release builds* with **play** ticked) uploads
the signed AAB, with its R8 mapping file, to the Play **internal testing**
track. It never touches closed testing or production; promote a build in the
Play Console. Setting it up:

1. Create the app in the Play Console (package `com.luenwarneke.waffle`) and
   upload the **first** AAB by hand: the Play API cannot create an app or its
   first build. Take it from a release or a manual run's `android` artifact.
2. In Google Cloud, create a service account, enable the *Google Play Android
   Developer API*, and download a JSON key as
   `~/.waffle-signing/play-service-account.json`.
3. Play Console → Users and permissions → invite the service account's email
   with *Release to testing tracks* for this app.
4. `scripts/generate_signing_keys.sh secrets` prints the `gh secret set` line.

While the Play app is still a draft (no release has gone out yet), Play only
accepts draft releases: set the repository variable `PLAY_RELEASE_STATUS` to
`draft` (`gh variable set PLAY_RELEASE_STATUS --body draft`) and delete it
once a release has been rolled out. The Android version code is the
workflow's run number, so every upload is unique.

The iOS build in the release workflow is **App Store signed** when the Apple
secrets below exist, and built with `--no-codesign` otherwise. With the App
Store Connect API key secrets as well, a GitHub Release published by a person
(or a manual run of *Release builds* with **testflight** ticked) uploads it to
TestFlight; the nightly dependency releases do not trigger the workflow (#80),
and pull requests never upload. The app record for `com.luenwarneke.waffle`
must already exist in App Store Connect (Apps → New App). The iOS build number is the workflow's
run number, so every upload is unique; the version name comes from
`pubspec.yaml`. macOS stays unsigned for now (issue #11).

`scripts/generate_signing_keys.sh` makes the keys in `~/.waffle-signing`
(outside the repository; back it up to a password manager):

```bash
scripts/generate_signing_keys.sh android      # Android upload keystore + password
scripts/generate_signing_keys.sh apple-csr    # Apple private key + CSR, then the portal steps it prints
scripts/generate_signing_keys.sh apple-p12 ~/Downloads/distribution.cer
scripts/generate_signing_keys.sh secrets      # prints the `gh secret set` commands to run
```

| Secret | What it is |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | Play upload key |
| `APPLE_CERTIFICATE_P12_BASE64`, `APPLE_CERTIFICATE_PASSWORD` | Apple Distribution certificate and its private key |
| `APPLE_PROVISIONING_PROFILE_BASE64` | App Store Connect profile for `com.luenwarneke.waffle` |
| `APPLE_TEAM_ID` | 10-character Apple Developer team id |
| `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64` | App Store Connect API key (App Manager role) for the TestFlight upload |
| `PLAY_SERVICE_ACCOUNT_JSON` | Google Play service account key for the internal-track upload |

The committed Xcode project keeps automatic signing with no team, so local
builds need no Apple account; CI switches the Runner target to manual signing
on its own checkout (`scripts/ios_ci_signing.py`).

## Checking it works (CPU, no device needed)

```bash
# Flutter: lint, widget tests, web build
flutter analyze && flutter test && flutter build web

# Native engine: same sherpa-onnx configs as lib/tts/tts_engine_mobile.dart
scripts/download_tts_model.sh
scripts/download_tts_model.sh kitten
python3 -m venv .venv && . .venv/bin/activate
pip install -r scripts/requirements.txt
python scripts/smoke_tts.py --out native-smoke.wav "Hello from Glowing Waffle."
python scripts/smoke_tts.py --engine kitten --out kitten-smoke.wav

# Web engine: same kokoro-js model and audio handling as web/tts_bridge.js.
# CUDA is skipped because onnxruntime-node 1.21.0's CUDA download is gone and
# the smoke test runs on the CPU EP anyway (#97).
cd scripts/web_smoke && ONNXRUNTIME_NODE_INSTALL_CUDA=skip npm ci && node smoke.mjs ../../web-smoke.wav
```

CI (`.github/workflows/ci.yml`) runs all of the above and uploads the WAVs as an
artifact. It also does a release-mode Android build (arm64) and, on a macOS
runner, release builds for macOS and iOS (`--no-codesign`), so AGP/Gradle and
Xcode/plugin breakage shows up in a PR instead of at tag time.

## Project layout

- `lib/` – Flutter app (Riverpod state, screens, TTS bridge).
- `lib/tts/` – TTS engine interface and platform implementations (web vs native), plus `tts_models.dart` (models, voices and their archives) and `model_store.dart` (first-run model download).
- `web/` – Web entry and `tts_bridge.js` (Kokoro via kokoro-js and Web Audio).
- `assets/tts/`, `assets/tts_kitten/` – optional staged model files for offline development (`scripts/download_tts_model.sh [kokoro|kitten]`); not bundled unless declared in `pubspec.yaml`.

## Architecture

- **UI**: Single app with a **Text** tab (all platforms) and **Web Reader** tab (Android, iOS, macOS only; hidden on web).
- **Bridge**: `TtsEngine` is implemented by `tts_engine_web.dart` (web) and `tts_engine_mobile.dart` (native), selected via conditional imports.
- **Web**: `tts_bridge.js` loads Kokoro, caches in session, and plays via the Web Audio API. Dart calls it with `dart:js_interop`.
- **Native**: Sherpa-ONNX loads the selected model — Kokoro 82M (with espeak-ng data and an en-US lexicon) or KittenTTS nano — from the app support directory, where it was downloaded and checksum-verified on first run, generates PCM, writes WAV to a temp file, and plays with `just_audio`.
- **Saving**: `TtsEngine.renderSamples()` returns the PCM for a save (native: one sherpa-onnx `generate` call; web: `renderSamples()` in the bridge), `lib/tts/wav.dart` encodes it as 16-bit mono WAV, and `lib/tts/audio_saver.dart` writes it — a Blob download on web, a file in a user-visible folder on native.

## Feedback

For bug reports and feature requests, [open an issue](https://github.com/Luen/glowing-waffle/issues/new) or email luenwarneke+waffle@gmail.com. The Feedback button in the app bar links to both, and to this source code.

## Privacy

The app collects no data; speech is generated on device. See [PRIVACY.md](PRIVACY.md) for the full policy (use its GitHub URL as the privacy policy link in App Store Connect and the Play Console).

## Licence

Copyright (C) 2026 Luen Warneke.

Waffle is free software: you can redistribute it and/or modify it under the
terms of the GNU General Public License as published by the Free Software
Foundation, either version 3 of the License, or (at your option) any later
version (`GPL-3.0-or-later`). It comes without any warranty. The full text is in
[`LICENSE`](LICENSE).

Third-party components keep their own licences, listed below.

## Third-party licences

See [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md). The models and libraries
are permissively licensed (Apache-2.0/MIT) with one exception: sherpa-onnx
compiles **espeak-ng (GPL-3.0-or-later)** into the native library every native
build ships, so native builds contain GPL-3.0 code (tracked in #32). The licence
texts themselves are in [`LICENSES/`](LICENSES/): GPLv3 for espeak-ng and
Apache-2.0 for sherpa-onnx and the models.

## Branding

Name, icon, palette, splash screens and store artwork are described in
[`docs/branding.md`](docs/branding.md); every icon size is generated from one
script, `scripts/branding/export.mjs`.
