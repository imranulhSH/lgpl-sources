# Provenance (Apple TV, appletvos-arm64)

- **Built** 2026-12-11 at 19:05 UTC by `scripts/build-tvos-ffmpeg-runtime.sh`
  in the shared player core's checkout at commit
  `ff16858c5f7c7338981e79d743df9d2fef6727de` (no uncommitted change,
  `artifact/TVOS-BUILD-EVIDENCE.json`), from the four archives in
  `Config/tvos-ffmpeg-sources.json` and the core's 19 patches
  (`build/nsurator-player-core-ff16858/` here holds those files).
- **Follows `tvos-ffmpeg-static-2026.11.12-cea30042`:** the upstream archives, the
  source lock, the build scripts and all 19 patches are byte for byte
  identical at the two commits, and FFmpeg's configure options are the same.
  These libraries were built again with Xcode 27.2 and its tvOS 27.2 SDK.
- **What the app links:** the eight static libraries of the `appletvos-arm64`
  slice, listed with their SHA-256 in `static-libraries-appletvos-arm64.sha256`.
  The tag's suffix, `8cf82979`, is the start of that file's SHA-256.
- **Checked in the app:** the executable of Nsuve for Apple TV 1.3.3 (build 1)
  contains this build's configure line, character for character, and nothing
  of the 2026-11-12 build's; the record of that app build names
  `artifact/TVOS-BUILD-EVIDENCE.json` by the SHA-256 given below. The
  `ThirdPartyNotices.manifest.json` inside 1.3.3 still lists the SHA-256 values
  of the 2026-11-12 libraries; for that version, go by this release.
- **Sources checked:** `source-manifest.json` lists the SHA-256 of each of the
  11,443 source files. This build's own source trees were not kept, so the list
  is the one recorded from the trees of the 2026-11-12 build, which used the
  same archives, scripts and patches; the sixteen libraries in it are this
  build's. `reconstruct.py` unpacks the four archives, applies the numbered
  patches and compares every file with that list; it was run on this release's
  files as published and verified all of them.
  `tvos-ffmpeg-static-2026.12.11-8cf82979-patched-sources.tar.xz` holds
  exactly those files.
- **Not checked:** the libraries have not been built again from this
  release's files, and the app has not been relinked with rebuilt libraries
  (`binaryRebuildVerified` and `appRelinkVerified` are `false` in
  `source-manifest.json`).
- **Build paths in the libraries:** none of the eight contains a home
  directory. FFmpeg compiles its configure line into each of its six libraries
  (`configure/ffmpeg-appletvos-arm64-configure.txt`, read from the library);
  the line names the build's temporary alias
  `/tmp/nsurator-tvos-core-413ccb7244e9`, Xcode's compiler and SDK, and
  `/opt/homebrew/bin/pkg-config`. `libavcodec.a` also has that alias in ten
  file-name strings (the paths of `bytestream.h` and `put_bits.h` under
  `sources/ffmpeg-8.1.2/libavcodec/`, which the assertions in those headers
  name). `libbluray.a` and `libdav1d.a` have no path of the build.
- **Licence switches:** the configure line has no `--enable-gpl`,
  `--enable-nonfree` or `--enable-version3`, and the libraries report "LGPL
  version 2.1 or later". `--disable-network`: no network protocol is compiled.
- **The alias:** `/tmp/nsurator-tvos-core-413ccb7244e9` is a link to the build's
  work directory (`.build/tvos-runtime` in the player core's checkout) that the
  build script makes, named after the start of the SHA-256 of that directory's
  path.
- **Not kept from this build:** FFmpeg's `config.mak`, the meson records and
  the build logs. Those of the 2026-11-12 build, made by the same scripts with
  the same options, are in `tvos-ffmpeg-static-2026.11.12-cea30042/records/`.
- **Left out of the records:** the `branch` line of `TVOS-BUILD-EVIDENCE.json`
  (an internal branch name; the file as the build wrote it has SHA-256
  `481b6a7ec3c0949637a8f08d68f823714e6384f3c6ab20a116b9b222b9f9e13d`).
  Of the player core's `scripts/` directory, only the scripts this recipe runs
  are here.
