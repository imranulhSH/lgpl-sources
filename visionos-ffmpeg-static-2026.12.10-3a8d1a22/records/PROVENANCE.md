# Provenance (Apple Vision Pro, xros-arm64)

- **Built** 2026-12-10 at 20:22 UTC by `scripts/build_ffmpeg_visionos.sh` in the
  app repository (`nsurator-visionos-native`, commit `6f323a1`), from the
  four archives in `scripts/ffmpeg/sources.lock.json` and the 19 patches in
  `scripts/ffmpeg/patches/series` (`build/nsurator-visionos-native/` here holds
  those files).
- **Follows `visionos-ffmpeg-static-2026.11.12-10903474`** (shipped in Nsuve for Apple Vision Pro 1.2.1 through
  1.2.5): the upstream archives, configure options, build script and all 19
  patches (`patchset.sha256=6a4c2ba6116cb21d0fe427ea8ac45f28fce54547f073b3793dbbb8a3a3c2f757`)
  are byte for byte identical. These libraries were built from scratch with
  Xcode 27.2 (`XROS27.2.sdk`, `Apple clang 21.0.0 (clang-2100.4.1.1)`) for
  Nsuve for Apple Vision Pro 1.2.6 (build 1) and later.
- **What the app links:** the eight static libraries of the `xros-arm64` slice,
  listed with their SHA-256 in `static-libraries-xros-arm64.sha256`. The tag's
  suffix, `3a8d1a22`, is the start of that file's SHA-256
  (`3a8d1a22163fddb305aa02c6c5b01bedca812774d4d8f08230f77a38e1e74f01`).
- **Patched sources:** `visionos-ffmpeg-static-2026.12.10-3a8d1a22-patched-sources.tar.xz` holds the four trees these
  libraries were built from, after patching (11,443 files; the `.orig` backups
  `patch` leaves, Meson's `.wraplock` and the build's marker are left out),
  matching the trees of `visionos-ffmpeg-static-2026.11.12-10903474` file for file.
- **2026-12-10, app commit `654d1cf`:** an unsigned Release archive of Nsuve for
  Apple Vision Pro 1.2.6 (build 1) was linked with these libraries and passed
  `scripts/archive_vision.py` validation (no directory of the building Mac in
  its executable or its SMB framework; the offer page links this release), and
  the relinking materials made from it relinked the executable.
- **Licence switches:** `!CONFIG_GPL=yes`, `!CONFIG_NONFREE=yes` and
  `!CONFIG_VERSION3=yes` in `configure/ffmpeg-xros-arm64-config.mak`;
  `FFMPEG_LICENSE` is "LGPL version 2.1 or later".
- **Paths in the records:** `$WORK` stands for the build's work directory
  (`artifacts/ffmpeg-work` in the app repository). The libraries contain no
  path of the build.
