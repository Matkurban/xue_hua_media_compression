## [2.5.0] - 2026-12-10

### Fixed

- **Dart session lifecycle (`lib/xue_hua_media_compression_method_channel.dart`)**:
  - Dispose the native job when `start(id)` throws after `createJob()` succeeds, preventing permanent native `jobs` map leaks across all platforms.
  - Complete `session.result` with `MediaCompressionException(MediaCompressionException.cancelled, 'Session disposed')` if `dispose()` is called before completion (while ignoring unobserved errors internally), preventing callers awaiting `session.result` from hanging forever.
- **Android**:
  - Delete temporary decode files immediately in a `finally` block in `ImageCompressor.decodeModern` (API 28–30 byte-source path) instead of relying on `deleteOnExit()`.
  - Recreate `executor` and `relayScope` on re-attachment in `XueHuaMediaCompressionPlugin` so detaching and re-attaching an engine no longer throws `RejectedExecutionException`.
- **macOS**:
  - Added `detachFromEngine(for:)` and idempotent `cleanup(registrar:)` in `XueHuaMediaCompressionPlugin.swift` to explicitly unregister `MediaCompressionHostApiSetup` and release all active jobs on engine teardown.
- **Windows**:
  - Paired `CoInitializeEx` with `CoUninitialize()` in `XueHuaMediaCompressionWindowsPlugin` destructor when COM was initialized.
  - Added `MainThreadDispatcher::Shutdown()` invoked from the main-thread plugin destructor to drain queued tasks and destroy `hwnd_` on the owning thread instead of risking cross-thread `DestroyWindow` failure.
  - Checked `IWICImagingFactory::CreateStream` / `InitializeFromMemory` HRESULTs, validated `destination.kind` (`0` or `1`, rejecting others with `unsupported`), and closed `out_stream` (`Reset()`) before reading output file size via `GetFileAttributesExW`.
- **Linux**:
  - Moved the worker thread's `std::shared_ptr<CompressionJob>` ownership into the final `PostToMain` callback so `g_object_unref(flutter_api)` always runs on the GLib main thread.
  - Distinguished missing paths (`notFound`) from non-regular files such as directories (`io`) in `compress_video_gst`, and rejected unknown video codecs with `unsupported` instead of falling back to H.264.
  - Cleared the libvips error buffer on `vips_thumbnail_image` failure, validated `destination.kind` (`0` or `1`), and removed partial output files on image encode failure.

### Changed

- **Native layered architecture & one-type-per-file refactor (Android, iOS, macOS, Windows, Linux)**: Reorganized all non-generated native sources into layered directories (`job/`, `codec/`, `image/`, `video/`) with strictly one type definition per file and synchronized `windows/CMakeLists.txt` and `linux/CMakeLists.txt`. Public Dart APIs and generated Pigeon/FFI files remain unchanged.
- **Example app refactor (`example/`)**: Rebuilt the demo app with `xue_hua_adaptive_sliding_layout` (`AdaptiveRouter` + `AdaptiveShellRoute`), `signal_wire` (`WireController` + `WireView` + `SignalBuilder`), and `xue_hua_file_operations: ^1.7.1`, featuring dedicated step-by-step Image Compression, Video Compression, and Platform Capabilities pages.

## [2.4.1] - 2026-11-24

### Fixed

- **iOS TestFlight / Xcode Archive & macOS Release FFI symbol stripping**: Xcode Archive (`DEPLOYMENT_POSTPROCESSING = YES` with default `STRIP_STYLE = all`) strips C trampoline exports from `xue_hua_media_compression_objc_gen/Messages.g.m` when statically linked into `Runner`, causing `dlsym(RTLD_DEFAULT, ...): symbol not found` at runtime. Moved `*_objc_gen/*.m` into a dedicated `DynamicLoadingBundled` Dart Native Code Asset (`hook/build.dart` with explicit `code_assets` and `hooks` dependencies), bound `lib/src/messages.g.ffi.dart` via `@ffi.DefaultAsset('package:xue_hua_media_compression/xue_hua_media_compression_objc_gen.dylib')` (maintained by `tool/generate_pigeon.dart`), and removed duplicate `.m` compilation from iOS/macOS `Package.swift` and `.podspec`. Works out of the box with zero host-app configuration changes.

## [2.4.0] - 2026-11-15

### Changed

- **Pigeon Native Interop (FFI / JNI) under platform-thread mode**: Upgraded Pigeon to `^30.0.2` (`pigeons/messages.dart`) and added `objective_c: ^9.6.4`, `jni: ^1.1.1`, and `ffi: ^2.2.0` (`pubspec.yaml`):
  - **Android (`useJni: true`)**: Migrated `MediaCompressionHostApi` and `MediaCompressionFlutterApi` to Pigeon JNI bindings (`Messages.g.kt`, `XueHuaMediaCompressionPlugin.kt`, `JobFlutterEventRelay.kt`).
  - **iOS / macOS (`useFfi: true`)**: Migrated `MediaCompressionHostApi` and `MediaCompressionFlutterApi` to Pigeon Objective-C / Swift FFI bindings (`Messages.g.swift`, `xue_hua_media_compression_objc_gen/xue_hua_media_compression.h`, `Messages.g.m`, `XueHuaMediaCompressionPlugin.swift`, `JobFlutterEventRelay.swift`).
  - **Windows / Linux**: Regenerated C++ / GObject Pigeon bindings (`windows/messages.g.h/.cpp`, `linux/messages.g.h/.cc`) with Pigeon `30.0.2` on Platform Channels, supporting `@async` capability queries and `MediaCompressionFlutterApi` callbacks.
- **Replaced per-job `EventChannel` with `@FlutterApi`**: `MediaCompressionFlutterApi` (`onProgress`, `onImageCompleted`, `onVideoCompleted`, `onError`) pushes progress, completion, and errors back to Dart and removes per-job `EventChannel` helpers (`JobEventStream.kt`, `JobEventStream.swift`, `windows/event_stream.h`).
- **Async capability queries (`@async`)**: Marked `queryImageCapabilities` and `queryVideoCapabilities` as `@async` in `pigeons/messages.dart` so native capability probing runs off the platform thread.
- **Split iOS and macOS implementations**: Removed the shared `darwin/` directory and created independent `ios/` (`import Flutter`, `detachFromEngine(for:)`, iOS `13.0+`) and `macos/` (`import FlutterMacOS`, `deinit`, macOS `10.15+`) SwiftPM / CocoaPods plugin packages.

### Fixed

- **Windows COM header inclusion**: Added `#include <objbase.h>` in `windows/xue_hua_media_compression_windows_plugin.cpp` so `CoInitializeEx`, `CoUninitialize`, and `COINIT_*` compile cleanly under `WIN32_LEAN_AND_MEAN`.
- **Documentation**: Updated `README.md` and `README.zh-CN.md` minimum version (`^2.4.0`), iOS minimum deployment target (`iOS 13 / macOS 10.15`), and separate `ios/` / `macos/` commands.

## 2.3.4

- Update Pigeon to `29.2.0`.
- Update Android build tools to `9.1.1`.

## 2.3.3

- Android: strip `display-width` / `display-height` before `MediaCodec` decoder configure (MPEG-4 on API 30).
- Android: map missing `content://` videos to `notFound` via `ContentResolver`.
- Tests: resolve `FileProvider` cache when `systemTemp` is `code_cache`; stream-read `/proc/self/maps`.

## [2.3.2] - 2026-10-26

### Fixed

- Android video no longer requires a hardware encoder or Media3 Transformer. `codecs` lists MediaCodec encoders that are installed (hardware or software). `encoderName` is `MediaCodecHW` only when a hardware video encoder is present, otherwise `null`. Compress results name the encoder that ran (`MediaCodec:H264`, `MediaCodecHW:H265`, ...). Missing H.264/H.265 throws `unsupported`.
- Android video honours `keepAudio` (AAC passthrough, or PCM transcode when the source is not AAC). When the source has audio and no AAC encoder is installed, `keepAudio: true` throws `unsupported` instead of dropping the track. `keepAudio: false` writes a silent MP4. `fps`, `maxDimension` (even dimensions), and `keyframeInterval` are applied. Cancel stops the encode and deletes the output. A missing file is `notFound`, a directory is `io`, and a corrupt file is `decode`. `content://` input is accepted.
- Android image errors match the other platforms: a missing file or `content://` is `notFound`, a file that exists but cannot be decoded is `decode`, and a directory is `io`. Cancelling an image compress deletes the output. Encode failures remove a partial file. HEIC output is advertised only on API 28+ when an HEVC encoder is installed.
- Jobs stay alive until the worker finishes, so `dispose` during an encode no longer frees the event channel out from under MediaCodec. Progress below `1.0` stays throttled, and the latest value is flushed before completion.

### Changed

- Android video encode uses `MediaCodec` + `MediaMuxer` (hardware when present, software otherwise) and image encode uses `Bitmap` / `ImageDecoder` / `HeifWriter`. The plugin does not use FFmpeg, libav, or Media3.

## [2.3.1] - 2026-10-26

### Fixed

- Darwin (iOS / macOS) image errors match the other platforms. A missing file is `notFound`, a file that exists but cannot be decoded is `decode`, and a directory is `io`. Cancelling an image compress deletes the output. Encode failures remove a partial file. `queryImageCapabilities` lists HEIC and WebP only when ImageIO can actually encode them. Reported file sizes are the real byte length.
- Darwin video `encoderName` is `VideoToolboxHW` only when a hardware encoder is present, otherwise `null`. Software H.264 stays in `codecs`. Compress results name the encoder that ran (`VideoToolbox:H264`, `VideoToolboxHW:H265`, ...). Frames smaller than 64px, or a hardware encoder that rejects the frame, fall back to the software encoder instead of failing.
- Darwin video honours cancel by stopping `AVAssetReader` / `AVAssetWriter` and deleting the output, including when `dispose` runs during the encode. `cancel` returns as soon as the flag is set. `cancelWriting` runs on a side queue, so the platform thread and the media callback cannot deadlock waiting for each other. The session always settles with `cancelled`. The event channel stays alive until the worker finishes. Missing files are `notFound`, directories are `io`, and corrupt files are `decode`. Odd dimensions are scaled to even numbers. `fps`, `maxDimension`, and `keyframeInterval` still apply. `keepAudio: true` transcodes non-AAC audio to AAC.
- Progress events are no longer dropped while a listener is attached: the first in-flight value is delivered, and a coalesced update is flushed before completion.
- Shared Darwin sources compile for iOS. `AVVideoEncoderSpecificationKey` is macOS-only, so the hardware encoder specification stays on the macOS writer settings. iOS still probes VideoToolbox and `AVAssetWriter` uses a hardware encoder when one is present.

### Added

- `example/integration_test/macos_driver_test.dart` and `ios_driver_test.dart` share one Darwin driver. Fixtures are QuickTime movies and PNGs built in Dart (ImageIO / VideoToolbox inputs). No FFmpeg.

## [2.3.0] - 2026-10-26

### Fixed

- Windows image errors match the other platforms: a missing file is `notFound`, a file that exists but cannot be decoded is `decode`, and a directory is `io`. Cancelling an image compress deletes the output. Nested destination directories are created. Encode failures remove a partial file. `queryImageCapabilities` lists only WIC codecs that are actually installed, and lossy `quality` applies to WebP and HEIC as well as JPEG.
- Windows video no longer reports H.264, H.265, and `encoderName: MediaTranscoder` unconditionally. `codecs` lists Media Foundation encoders that are installed (hardware or software). `encoderName` is `MediaFoundationHW` only when a hardware video encoder is present, otherwise `null`. Compress results name the encoder that ran (`MediaFoundation:H264`, `MediaFoundationHW:H265`, ...).
- Windows video honours `keepAudio` (AAC via Media Foundation). When the source has audio and no AAC encoder is installed, `keepAudio: true` throws `unsupported` instead of dropping the track. `keepAudio: false` still writes a silent MP4. `fps`, `maxDimension` (even dimensions), and `keyframeInterval` are applied. Cancel stops the encode and deletes the output. Missing files are `notFound`; corrupt files are `decode`. The Media Foundation H.264/HEVC encoder rejects frames below 64x64, so an even output smaller than that throws `unsupported` and does not write a file.
- Jobs stay alive until the worker finishes, so `dispose` during an encode no longer frees the event channel out from under the encoder.
- The example no longer throws when a format or codec list is empty.

### Changed

- Windows video encode stays on Media Foundation (Source Reader + Sink Writer, hardware when present, software otherwise). It does not use FFmpeg, libav, or GStreamer.

## [2.2.1] - 2026-10-26

### Fixed

- Linux image load errors: a missing file is `notFound`; a file that exists but cannot be decoded is `decode`.
- Cancelling an image compress deletes the output file that native code already wrote.
- `queryVideoCapabilities().encoderName` is `null` unless a hardware GStreamer encoder is installed. Software encoders stay in `codecs`, and the compress result still names the element that ran (`GStreamer:x264enc`, ...). The example no longer labels a software encoder as hardware.
- Linux `keepAudio: true` fails with `unsupported` when the source has audio but no AAC encoder (`fdkaacenc` / `voaacenc`) is installed, instead of dropping the track.
- Jobs stay alive until the worker finishes, so `dispose` during an encode no longer frees the event channel out from under GStreamer. Progress events are no longer dropped while the client is listening.
- `CompressionSession.progress` replays the latest value to a new listener.
- The example disposes a session after success, cancel, and failure.

## [2.2.0] - 2026-10-21

### Changed

- Ship as one Flutter plugin package. Platform implementations and the platform interface now live in `xue_hua_media_compression` instead of separate endorsed packages.
- Public Dart API is unchanged. Import `package:xue_hua_media_compression/xue_hua_media_compression.dart` as before. `MediaCompressionPlatform` is exported from that library; the method channel is `package:xue_hua_media_compression/xue_hua_media_compression_method_channel.dart`.
- Generate Pigeon bindings with `29.0.11`. Android and Darwin `@async` host methods are `suspend` / `async`; Linux and Windows keep the response-callback host API.

## [2.1.0] - 2026-10-13

### Changed

- Require `xue_hua_media_compression_linux ^2.1.0`: Linux video compression now uses GStreamer (hardware encoders with automatic software fallback), honours `keepAudio`, and needs new system packages (see README).

## [2.0.7] - 2026-10-13

### Fixed

- Require `xue_hua_media_compression_linux ^2.0.3`, which fixes the Linux compile error (`-Wunused-result`).

## [2.0.6] - 2026-10-08

### Changed

- **Android toolchain**: Require `xue_hua_media_compression_android` 2.0.3. The Android implementation and the example use Android Gradle Plugin 9.1.0, Gradle 9.3.1, and Kotlin 2.4.0. The example compiles against Android SDK 37.
- Install constraint is `^2.0.6`.

## [2.0.5] - 2026-09-21

### Added

- **Package skills**: Ship `xue-hua-media-compression-image` and `xue-hua-media-compression-video` under `skills/`. Consumers install them with `dart run skills@ get`.

### Fixed

- **README matches the 2.x API**: Document `keepAudio` (default `true`, ignored on Windows/Linux), correct install constraint `^2.0.5`, session usage (`queryCapabilities`, `progress`, `result`, `dispose`), and the Chinese Windows requirements row.

## [2.0.2] - 2026-08-24

### Fixed

- **Windows MAX_PATH build**: Shorten the Windows MSBuild target so `.tlog` / `lastbuildstate` paths stay under MAX_PATH (260); register via `XueHuaMediaCompressionWindowsPluginCApi`; silence VS 18 `/await` experimental-coroutine deprecation.

## [2.0.1] - 2026-08-21

### Fixed

- Documented Flutter requirement is now `>= 3.44.0` (was 3.16); Dart `>= 3.12.0`.

## [2.0.0] - 2026-08-20

### Breaking

- Rewrote the plugin as a **federated** package (no Web). Rust, Cargokit, and `flutter_rust_bridge` are gone. Each OS uses its own hardware pipeline.
- All 1.x method names are removed (`initialize`, `compressWith`, `compressFile`, `videoBackendName`, `ImageOptions.speed`, ...). Callers must migrate to the session API.
- Android `minSdk` is **23**. Video output is always **MP4 without audio**.

### Added

- `XueHuaMediaCompression.image` / `.video` with `queryCapabilities()` and `compress(...)` returning `CompressionSession` (`progress` stream, `result`, `cancel`, `dispose`). Progress is pushed from native EventChannels.
- Per-platform packages: `_android` (Media3 Transformer + ImageDecoder), `_darwin` (ImageIO + AVAssetWriter), `_windows` (WIC + MediaTranscoder), `_linux` (libvips + FFmpeg VAAPI).
- Structured `MediaCompressionException` codes (`unsupported`, `hardwareUnavailable`, `cancelled`, ...).

## [1.4.0] - 2026-08-13

### Changed

- **Android `compileSdk` 36**: Plugin `compileSdkVersion` raised from 33 to 36 so the library builds against current Android / Flutter toolchains. Host apps that still pin a lower `compileSdk` should bump it to at least 36.
- **Android `minSdk` 21**: Plugin `minSdkVersion` raised from 19 to 21 (Android 5.0). Apps that still target API 19–20 can no longer consume this plugin without raising their own `minSdk`.
- **Example Android Gradle Plugin**: Example app AGP updated from 8.11.1 to 8.13.2.

## [1.3.4] - 2026-07-13

### Fixed

- **macOS/iOS Pod build scripts CRLF**: Ensure `cargokit/*.sh` ship with LF line endings and add `.gitattributes` so Windows `autocrlf` checkouts cannot republish CRLF scripts. Fixes Xcode `PhaseScriptExecution` failure (`set: - : invalid option`) when integrating from pub.dev.

## [1.3.3] - 2026-07-12

### Fixed

- **Windows Media Foundation video encode**: Replaced the fragile direct async hardware MFT `ProcessInput`/`ProcessOutput` loop with `IMFSourceReader` + `IMFSinkWriter`. Fixes build errors against `windows` 0.62 and runtime failures (`MF_E_TRANSFORM_ASYNC_LOCKED` `0xC00D6D77`, `MF_E_INVALIDMEDIATYPE` `0xC00D36B4`, `MF_E_NOTACCEPTING` `0xC00D6D65`, `E_UNEXPECTED` `0x8000FFFF`). SinkWriter correctly handles sync/async and hardware/software encoders; NV12 scaling is applied before write when `max_dimension` requires it. Covered by Windows unit tests (synthetic SinkWriter encode, full compress round-trip, scale-down).

## [1.3.2] - 2026-07-10

- Android: use `current_thread` FRB handler to avoid `pthread_key` exhaustion when multiple plugins coexist.

## [1.3.1] - 2026-07-04

- Optimized initialization.

## [1.3.0] - 2026-07-02

### Fixed

- **Rust 2024 edition compatibility**: Fix Android Gradle and cross-platform Rust builds after `edition = "2024"`: `extern "C"` FFI blocks now use `unsafe extern "C"`, and `unsafe fn` bodies wrap NDK / WMF / CoreVideo calls in explicit `unsafe { }` blocks (`unsafe_op_in_unsafe_fn` / E0133). Resolves `assembleDebug` / `cargo build` failures on current Rust toolchains.

## [1.2.2] - 2026-07-02

### Fixed

- **Android NDK context init**: Align with sibling plugins (`xue_hua_audio`, `xue_hua_device_info`): Kotlin `XueHuaMediaCompressionPlugin` with `@JvmStatic initAndroid`, dedicated `rust/src/android_init.rs`, and `CONTEXT_HOLDER` idempotent guard. Fixes `assertion failed: previous.is_none()` panic when `onAttachedToEngine` is called more than once during plugin registration.
- **Removed unused `mediacodec` dependency**: Android hardware video encoding still uses the custom NDK FFI (`platform/android/ndk.rs`).

## [1.2.1] - 2026-06-30

- Fix Android build error.

## [1.2.0] - 2026-06-30

### Changed

- **Sealed external seam**: FRB `rust_input` narrowed to `api::media` + `api::traits`; internal compressors moved behind `route` module with free-function dispatch. Dart bindings no longer export `AppleVideoCompressor`, `GenericImageCompressor`, or scaffold `greet`.
- **Removed `apple_stub.rs`**: `platform::apple` compiles only on iOS/macOS.
- **Removed `RustLib` from public export**: Use `XueHuaMediaCompression.initialize()` instead.

### Breaking

- Removed public export of `RustLib`.
- Removed generated Dart bindings for direct compressor access (`AppleVideoCompressor.compress`, `GenericImageCompressor.compress`, `greet`). Use `XueHuaMediaCompression.image` / `.video` instead.

## [1.1.1] - 2026-06-29

### Fixed

- **Android JNI (`jni` 0.22)**: Migrated `android_file.rs` from deprecated `JNIEnv` to `Env` / `EnvUnowned`; `JavaVM::attach_current_thread` now uses the closure API; `JObject::from_raw` and `jni_str!` / `jni_sig!` updated for 0.22. Removes `deprecated type alias jni::JNIEnv` build warnings.

## [1.1.0] - 2026-06-28

### Changed

- **Direct path input**: File picker paths (`xFile.path`) are passed directly to Rust; no Dart-side cache copy or `readAsBytes`. Rust normalizes `file://` prefixes and reads files by path.
- **Android `content://`**: Opened in Rust via `ContentResolver` + fd for `AMediaExtractor` (streaming, no full-file load in Dart).
- **Linux video streaming**: VA-API pipeline decodes and encodes one frame at a time with a fixed surface pool; no longer buffers all NV12 frames in memory (same class of OOM fix as Apple VideoToolbox).
- **Apple (macOS/iOS) video streaming**: VideoToolbox pipeline streams decode+encode per frame instead of loading all `CVPixelBuffer`s.
- **Output path parent dirs**: Rust creates parent directories before writing image/video output (`prepare_output_path`).
- **Example temp dir**: Example uses `Directory.systemTemp` instead of `path_provider` (avoids macOS native dependency conflicts).

### Removed

- **`ensureLocalFileInput` / `ensureLocalVideoInput`**: Removed from the public API; use direct paths instead.

## [1.0.0] - 2026-06-27

First public release.

### Added

- **Image compression**: Pure Rust pipeline on all platforms; output JPEG, PNG, WebP, GIF, AVIF; optional HEIC (build-time feature). Supports quality, max-dimension downscale, and format-specific speed options.
- **Video compression**: Platform-native hardware encoding with MP4 muxing:
  - Android — AMediaCodec (NDK)
  - iOS / macOS — VideoToolbox
  - Windows — Media Foundation
  - Linux — VA-API
- **Dart facade API**: `XueHuaMediaCompression.initialize()`, `.image.*`, `.video.*`, and `videoBackendName()` for diagnostics.
- **`ensureLocalVideoInput` helper**: Copies picker `content://` or inaccessible paths to a local cache file on Android (with size and container validation).
- **Example app**: Interactive demo for image and video compression in `example/`.
- **Multi-platform FFI plugin**: Android, iOS, macOS, Windows, Linux via Cargokit + `flutter_rust_bridge` 2.12.
