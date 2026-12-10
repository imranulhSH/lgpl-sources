# Apple Vision Pro app: FFmpeg libraries built 2026-12-10 (static)

Release tag: `visionos-ffmpeg-static-2026.12.10-3a8d1a22`

This folder and its release are the corresponding source for the FFmpeg,
libbluray, libudfread and dav1d code inside Nsuve for Apple Vision Pro from
version 1.2.6 (build 1).

## Which app builds use it

Nsuve for Apple Vision Pro, from version 1.2.6 (build 1) (app commit `654d1cf`).
Earlier distributed versions of Nsuve for Apple Vision Pro (1.2.1 build 1
through 1.2.5 build 1) use `visionos-ffmpeg-static-2026.11.12-10903474`.

This release has the exact same four upstream archives, build script
(`build/nsurator-visionos-native/scripts/build_ffmpeg_visionos.sh`), configure
options and 19 patches as `visionos-ffmpeg-static-2026.11.12-10903474`, rebuilt from scratch on 2026-12-10 with
Xcode 27.2 (`XROS27.2.sdk`, `Apple clang 21.0.0 (clang-2100.4.1.1)`). See
`records/PROVENANCE.md`.

The libraries are linked **statically** into the app's executable,
`NsuratorVision.app/NsuratorVision` (the app is named Nsuve on the device): the
eight static libraries `libavformat`, `libavcodec`, `libavutil`, `libavfilter`,
`libswresample`, `libswscale`, `libbluray` (which contains libudfread) and
`libdav1d`, for arm64 visionOS devices (`xros-arm64`). Their SHA-256 values are
in `records/static-libraries-xros-arm64.sha256`; the tag ends with the first
eight digits of that file's own SHA-256 (`3a8d1a22`).

The app's SMB support, AMSMB2 and libsmb2, is a separate dynamic framework
(`AMSMB2.framework`) built from the same sources and patches as the iPhone's,
byte for byte: see the release `ios-1.2.1-156-amsmb2-4.0.3-libsmb2-aff9fa6`.

## Components

| Component | Licence | Upstream archive (attached unchanged) | SHA-256 | Our changes |
|---|---|---|---|---|
| FFmpeg 8.1.2 | LGPL-2.1-or-later | https://ffmpeg.org/releases/ffmpeg-8.1.2.tar.xz | `464beb5e7bf0c311e68b45ae2f04e9cc2af88851abb4082231742a74d97b524c` | 15 patches, see `ffmpeg/CHANGES.md` |
| libbluray 1.4.1 | LGPL-2.1-or-later | https://code.videolan.org/videolan/libbluray/-/archive/1.4.1/libbluray-1.4.1.tar.gz | `e22381a313a231d94ddf9180564b36d803f33bdfc7c0b53c03868bc43e5d163d` | 4 patches, see `libbluray/CHANGES.md` |
| libudfread 1.2.0 | LGPL-2.1-or-later | https://code.videolan.org/videolan/libudfread/-/archive/1.2.0/libudfread-1.2.0.tar.gz | `adcce1190925f9d35a477757c5e3f0e221315d14d3d45b4ae62540ea0925f877` | none |
| dav1d 1.5.3 | BSD-2-Clause | https://code.videolan.org/videolan/dav1d/-/archive/1.5.3/dav1d-1.5.3.tar.gz | `cbe212b02faf8c6eed5b6d55ef8a6e363aaab83f15112e960701a9c3df813686` | none |

These are the same upstream archives and 19 patches as `visionos-ffmpeg-static-2026.11.12-10903474`. Eighteen of
the nineteen patches are, byte for byte, the ones of the same names in
`ios-ffmpeg-runtime-2026.11.09.1-6e09d2b2`; the nineteenth,
`ffmpeg-videotoolbox-visionos.patch`, makes FFmpeg's VideoToolbox code build and
work on visionOS.

## Build configuration

- Recipe: `build/nsurator-visionos-native/scripts/build_ffmpeg_visionos.sh`, with
  the source lock `scripts/ffmpeg/sources.lock.json` and the patch series
  `scripts/ffmpeg/patches/series` next to it.
- FFmpeg configure line: `records/configure/ffmpeg-xros-arm64-configure.txt`
  (full record: `ffmpeg-xros-arm64-config.mak`). The `base` link profile,
  static: `--enable-static --disable-shared --enable-pic --disable-programs
  --disable-doc --disable-debug --disable-avdevice --disable-devices
  --enable-avcodec --enable-avformat --enable-avutil --enable-swresample
  --enable-swscale --enable-libbluray --enable-videotoolbox --enable-libdav1d
  --disable-network`, plus `--enable-cross-compile --target-os=darwin
  --arch=arm64 --cc=clang --pkg-config=pkg-config` and
  `-target arm64-apple-xros27.0` compiler and linker flags. The line names no
  directory: `configure` runs through the relative link `src/`, the SDK comes
  from `SDKROOT`, and the install prefix is given to `make install`. GPL,
  nonfree and version3 are off (`!CONFIG_GPL`, `!CONFIG_NONFREE`,
  `!CONFIG_VERSION3` in the record); the libraries report "LGPL version 2.1 or
  later". No network protocol and no TLS is compiled: the app reads files
  through its own I/O.
- In the meson records and `config.mak`, `$WORK` stands for the build's work
  directory.
- libbluray: meson, static, release; tools, devtools, examples and docs off;
  `-Dbdj_jar=disabled -Dfreetype=disabled -Dfontconfig=disabled
  -Dlibxml2=disabled -Dembed_udfread=true -Dforce_fallback_for=libudfread`
  (`records/meson/`).
- dav1d: meson, static, release; tools, tests, examples and docs off.
- Toolchain: `records/toolchain.txt` and `records/BUILD-INFO-xros-arm64.txt`
  (Xcode 27.2, visionOS 27.2 SDK, Apple clang 21.0.0 (clang-2100.4.1.1),
  target `arm64-apple-xros27.0`; meson 1.11.2, ninja 1.13.2, pkg-config 2.5.1).

## Folder contents

| Path | What it is |
|---|---|
| `ffmpeg/patches/`, `libbluray/patches/` | Our patches, numbered in the order they are applied |
| `ffmpeg/CHANGES.md`, `libbluray/CHANGES.md` | Dated change notices |
| `libudfread/`, `dav1d/` | Licences and source notes (no changes) |
| `*/COPYING*`, `ffmpeg/LICENSE.md` | Licence texts taken from the upstream sources |
| `build/nsurator-visionos-native/scripts/` | The app repository's build script, source lock, probe program and patch series, in its layout |
| `records/` | The configure and meson records, the toolchain, the eight libraries' SHA-256 values and how they were checked (`PROVENANCE.md`) |
| `release-assets.sha256` | SHA-256 of every file attached to the release |

## Rebuilding the libraries

You need a Mac with Xcode (these libraries were built with Xcode 27.2 and its
visionOS 27.2 SDK), meson, ninja, pkg-config and python3. The directory must not
contain spaces.

```sh
mkdir /absolute/path/without/spaces && cd /absolute/path/without/spaces
tar -xzf /path/to/visionos-ffmpeg-static-2026.12.10-3a8d1a22-build-scripts-and-records.tar.gz --strip-components=1
mkdir archives
cp /path/to/ffmpeg-8.1.2.tar.xz /path/to/libbluray-1.4.1.tar.gz \
   /path/to/libudfread-1.2.0.tar.gz /path/to/dav1d-1.5.3.tar.gz archives/
NV_FFMPEG_ARCHIVES="$PWD/archives" NV_FFMPEG_SLICES=xros-arm64 \
  build/nsurator-visionos-native/scripts/build_ffmpeg_visionos.sh
```

`visionos-ffmpeg-static-2026.12.10-3a8d1a22-patched-sources.tar.xz` holds the four trees after patching
(`sources/ffmpeg-8.1.2`, `sources/libbluray-1.4.1` with libudfread in
`contrib/libudfread`, `sources/libudfread-1.2.0`, `sources/dav1d-1.5.3`), for
reading or for building by hand with the commands in the records.

## Replacing the libraries in the app

The app links these libraries statically. To use modified libraries, the app's
executable must be linked again with them, which needs the app's own object
files. **This repository does not contain them.** In the app, Settings › About ›
Open-Source Licenses › Source Code and Relinking Materials (设置 › 关于 › 开源许可 ›
源代码和重新链接材料) says how to ask for the materials needed to relink; see also
https://www.nsurator.com/support.html#oss.

What visionOS allows: like iOS, it runs only code signed by Apple or by a
developer certificate whose provisioning profile includes the device. Copies of
the app installed from the App Store are encrypted and signed by Apple, so a
relinked executable runs only in a copy of the app that you sign and install
yourself.

## What we could not pin

- The archives `libdav1d.a` and `libbluray.a` are made by meson's `ar`, which
  writes each member's build date and the builder's user and group ids into
  the archive. Their SHA-256 values therefore change in every rebuild, although
  every member stays byte for byte the same with the same Xcode. To compare
  them, unpack them (`ar -x`) and compare the members.

## 中文说明

本目录和同名 Release 是 Nsuve Apple Vision Pro 版（1.2.6 build 1 及以后）中
FFmpeg 8.1.2、libbluray 1.4.1、libudfread 1.2.0、dav1d 1.5.3 的对应源码。

- 适用版本：Nsuve Apple Vision Pro 版 1.2.6（build 1，应用提交 `654d1cf`）及以后。
  更早对外发布的版本（1.2.1 build 1 至 1.2.5 build 1）使用 `visionos-ffmpeg-static-2026.11.12-10903474`。
- 上游源码包、构建脚本、配置参数和全部 19 个补丁与 `visionos-ffmpeg-static-2026.11.12-10903474` 完全一致，于
  2026-12-10 使用 Xcode 27.2（`XROS27.2.sdk`、`Apple clang 21.0.0 (clang-2100.4.1.1)`）
  从头构建。详见 `records/PROVENANCE.md`。
- 这些库**静态链接**进应用主程序 `NsuratorVision.app/NsuratorVision`（在设备上叫
  Nsuve），共 8 个静态库，SHA-256 见 `records/static-libraries-xros-arm64.sha256`；
  标签末尾的 8 位（`3a8d1a22`）就是这个文件自身 SHA-256 的前 8 位。
- SMB 支持（AMSMB2 和 libsmb2）是单独的动态框架 `AMSMB2.framework`，源码和补丁与
  iPhone 版逐字节相同，见 `ios-1.2.1-156-amsmb2-4.0.3-libsmb2-aff9fa6`。
- 替换：由于是静态链接，需要用应用自己的目标文件重新链接主程序。**本仓库不包含这些
  目标文件**，获取方式见应用里的 设置 › 关于 › 开源许可 › 源代码和重新链接材料，以及
  https://www.nsurator.com/support.html#oss 。
