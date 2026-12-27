# Nsuve for Android · libsmb2

Release tag `android-libsmb2-aff9fa6-05fb39ef`

This release covers the shared library `libsmb2.so` used for read-only
SMB guest access in Nsuve for Android. The suffix `05fb39ef` is the first
eight digits of the arm64-v8a library's SHA-256. Each library is packaged
under `lib/<ABI>/` in an APK or its ABI split. The separate app library
`libnsuveguest.so` links it dynamically.

## Source and licence

- `libsmb2.tar.gz` is the exact input archive for Android. SHA-256
  `28a445b8e98dad06173d27e8246b04c4472e9266fbcef3869584adb97c53776f`.
  The extracted source corresponds to Git tree
  `8cc99bdd63b0bbb67d368579d3fccda5a9956fe5`.
- The upstream archive is from [sahlberg/libsmb2 at aff9fa6](https://github.com/sahlberg/libsmb2/tree/aff9fa6ba9f41cfd3c15d184554601ec3f6d8d03).
  Our two changes to that library are documented in `CHANGES.md` and
  included in `patches/`. They are already applied in `libsmb2.tar.gz`.
- The library and its headers are licensed under LGPL 2.1 or later.
  See `libsmb2/COPYING` and `libsmb2/LICENCE-LGPL-2.1.txt`. The examples
  have their own terms and are not built or distributed in the app.

## Build and verify

Download all files from this release into one directory. Use macOS, NDK
28.2.13676358, CMake, Make and Python 3. The exact tools and configuration
records are under `records/`. Use an empty output directory.

```sh
shasum -a 256 -c SHA256SUMS
mkdir work && cd work
tar -xzf ../android-libsmb2-aff9fa6-05fb39ef-build-scripts-and-records.tar.gz --strip-components=1
export ANDROID_NDK=/path/to/ndk/28.2.13676358
build/rebuild.sh ../libsmb2.tar.gz "$PWD/out"
python3 build/verify.py rebuilt out/lib
```

The standalone script runs the Android library steps from the original
`build/nsurator-android-native/native/smb/build.sh` without building the
separate app JNI code. It builds only the shared SMB library for API 26,
with Kerberos, GSSAPI and examples disabled. The results are under
`out/lib/<ABI>/libsmb2.so`.

For the unmodified distributed libraries, extract all four ABI directories
and run `python3 build/verify.py shipped /path/to/lib`. This checks the
entire files against `records/libraries.sha256`. An individual file can be
checked directly against its entry in that list.

The linker's GNU build ID can depend on the build directory. On 2026-12-27,
two clean builds matched all four project binaries byte for byte outside
that 20-byte field. The `rebuilt` check verifies the location and format
of that note, then treats its 20-byte value as zero in memory for both
sides of the comparison. No input files are modified. The original
identifiers are in `records/build-ids.txt`.

## Replacing the library

Use a compatible shared library of the same ABI and SONAME `libsmb2.so`,
including the symbols in `records/app-imports.txt`. Use 16 KB page alignment
on 64-bit targets. On a test device use `adb shell pm path com.nsurator.android`
and pull each APK. For a single APK, work on a copy named `app.apk`.
For a split installation, edit the split that contains the matching ABI.
For example, with Android SDK build tools on your PATH:

```sh
mkdir -p lib/arm64-v8a
cp out/lib/arm64-v8a/libsmb2.so lib/arm64-v8a/
zip -0 app.apk lib/arm64-v8a/libsmb2.so
zipalign -P 16 4 app.apk aligned.apk
apksigner sign --ks my.keystore --out mine.apk aligned.apk
apksigner verify mine.apk
```

Use a spare device or emulator with no existing installation, then run
`adb install mine.apk`. For splits, sign every part with the same key and
use `adb install-multiple` with all the signed parts. Your own key cannot
update an installation signed with a different key. Uninstalling the
original app may permanently remove files and the keys for Private Space.
