# Android app: FFmpeg 8.1.2

Release tag: `android-ffmpeg-8.1.2-0bee6875`

This folder and its release are the corresponding source for `libavcodec.so`,
`libavutil.so` and `libswresample.so` inside Nsuve for Android, from the first
build distributed with them (the version and build number are added here when it
ships). `0bee6875` is the beginning of the SHA-256 of the arm64 `libavcodec.so`.

## The shipped binaries

Three shared libraries for each of four processors, in `lib/<processor>/` of the
APK. They are stored there exactly as built, so the SHA-256 can be compared
directly:

| File in the APK | SHA-256 |
|---|---|
| `lib/arm64-v8a/libavcodec.so` | `0bee68755ce7d2b43f19db173193508dad0b923cd8cb201fe58acf2febaf7d5d` |
| `lib/arm64-v8a/libavutil.so` | `95ab1d825dbc255aef84887806d171b001a82776fe979c9881153f5a94b5adea` |
| `lib/arm64-v8a/libswresample.so` | `dbe0d838f915819a5d487437c14a32ebc9228539ed72c99f8aae5a3023d831a8` |
| `lib/armeabi-v7a/libavcodec.so` | `8ebb16cdbbdaa2858634cae8d35b3cdc1a699d195df5fc055e4e0d6cab9c2c70` |
| `lib/armeabi-v7a/libavutil.so` | `f68a5259ef91fb1c6860fce325ca97b4293241971dbfcb1db9d071fe1d809936` |
| `lib/armeabi-v7a/libswresample.so` | `4eaaa5d270755b30f6944c57f5f6d3ea65b4119c2314ec9d5317b74855c87097` |
| `lib/x86/libavcodec.so` | `cc174b1cc3b739d7f02614f0fe8969c1a28b2ea92c0579608cbfa1d96423113d` |
| `lib/x86/libavutil.so` | `bf205728ddb70988cb8f7e9d441fe833e143a430402f11e3577c2aaae556e8d8` |
| `lib/x86/libswresample.so` | `297274bb13185ca8015aad639ccfd611ba04883182130029996e2d6b54c7660a` |
| `lib/x86_64/libavcodec.so` | `d552670fa9c44c6b45dd7856b55255f6cf3363f208764a54e0edc1905ba0dfa1` |
| `lib/x86_64/libavutil.so` | `ec9cd35bd0892343a30204d4ddedc0dc7a5b1bc9328edf9c0d58ae8f396f4ae2` |
| `lib/x86_64/libswresample.so` | `2852ce6607e2ec7b85ce23cc1ddac21c2458ca024e7230f05dab006ca7cab321` |

`libnsuveffmpeg.so` beside them is the app's own code. It links the three
dynamically and has nothing of FFmpeg inside.

## Component

| Component | Licence | Upstream archive (attached unchanged) | SHA-256 | Our changes |
|---|---|---|---|---|
| FFmpeg 8.1.2 | LGPL-2.1-or-later | https://ffmpeg.org/releases/ffmpeg-8.1.2.tar.xz | `464beb5e7bf0c311e68b45ae2f04e9cc2af88851abb4082231742a74d97b524c` | none |

## Build configuration

- Script: `build/nsurator-android-native/native/ffmpeg/build.sh`.
- Decoders and three parsers only: no encoders, demuxers, protocols, filters or
  scaler, and no external library.
- FFmpeg configure lines: `records/configure/<processor>-configure.txt` (full
  record: `-config.h`, `-config_components.h` and `-config.mak`). GPL, nonfree
  and version3 are off (`CONFIG_GPL 0`, `CONFIG_NONFREE 0`, `CONFIG_VERSION3 0`).
- Toolchain: `records/toolchain.txt`. Minimum Android 8.0 (API 26). The 64-bit
  libraries are aligned for 16 KB pages.

## Folder contents

| Path | What it is |
|---|---|
| `ffmpeg/` | Licence texts from the upstream source |
| `build/` | The build script, where it is in the app's repository |
| `records/` | Configure records, toolchain, `libraries.sha256`, and the 38 functions the app uses (`app-imports.txt`) |

## Rebuilding

You need a Mac, Android NDK 28.2.13676358 (r28c) and nasm. The path of the
folder must not have a blank in it.

```sh
mkdir work && cd work
tar -xzf ../android-ffmpeg-8.1.2-0bee6875-build-scripts-and-records.tar.gz --strip-components=1
export ANDROID_NDK=/path/to/ndk/28.2.13676358
build/nsurator-android-native/native/ffmpeg/build.sh ../ffmpeg-8.1.2.tar.xz "$PWD/out" arm64-v8a armeabi-v7a x86_64 x86
```

The libraries are then in `out/ffmpeg/<processor>/lib/`. The build is
reproducible. On 2026-12-27 a clean rebuild matched the twelve library
files in the Android project byte for byte.

## Replacing the libraries in the app

A replacement must:

- have the same file name and SONAME (`libavcodec.so`, `libavutil.so`,
  `libswresample.so`);
- be built for the same processor and Android 8.0 (API 26) or lower, with 16 KB
  alignment if it is a 64-bit one;
- be interface-compatible: libavcodec 62, libavutil 60, libswresample 6, with
  every function in `records/app-imports.txt` under the version name given there.

Get the APK from the phone. From Google Play the app comes in parts, and the
libraries are in the one named after your processor:

```sh
adb shell pm path com.nsurator.android
adb pull /path/reported/by/adb/base.apk app.apk
```

Put your library in without compression, align the APK and sign it with a key
of your own (`zipalign` and `apksigner` are in the Android SDK's build-tools):

```sh
mkdir -p lib/arm64-v8a && cp /path/to/libavcodec.so lib/arm64-v8a/
zip -0 app.apk lib/arm64-v8a/libavcodec.so
zipalign -P 16 4 app.apk aligned.apk
apksigner sign --ks my.keystore --out mine.apk aligned.apk
```

Use a spare phone or emulator without Nsuve installed. A differently signed
build cannot update an existing installation. Uninstalling the original app
can permanently remove local files and the keys for Private Space. For a
split installation, pull every part, modify the matching ABI split and sign
all parts with the same key. Install them together with
`adb install-multiple`. For a single APK, use `adb install mine.apk`.
