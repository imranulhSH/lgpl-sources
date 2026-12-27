#!/bin/bash
# SPDX-License-Identifier: LGPL-2.1-or-later
#
# Builds the FFmpeg in Nsuve for Android: decoders only, under the LGPL 2.1 or later, as shared libraries of its own.
# FFmpeg's source is used as it was released, without a patch.
#
#   native/ffmpeg/build.sh <ffmpeg-8.1.2.tar.xz> <work folder> <target>...
#
# A target is arm64-v8a, armeabi-v7a, x86_64, x86, or host (this Mac, for the unit tests). The result is in
# <work folder>/ffmpeg/<target>/{include,lib}. The path of the work folder must not have a blank in it.
# ANDROID_NDK is the folder of the NDK; without it the one of this version in the Android SDK is taken.
set -euo pipefail

VERSION=8.1.2
SHA256=464beb5e7bf0c311e68b45ae2f04e9cc2af88851abb4082231742a74d97b524c
NDK_VERSION=28.2.13676358
API=26

# What Media3 can hand over (see FfmpegCodecs.kt), and the parsers of the sound codecs that come without frame boundaries
VIDEO=h264,hevc,mpeg1video,mpeg2video,mpeg4,msmpeg4v2,msmpeg4v3,h263,vc1,vp8,vp9,mjpeg
AUDIO=aac,ac3,eac3,dca,truehd,mp3float,flac,alac,vorbis,opus,amrnb,amrwb,pcm_mulaw,pcm_alaw
PARSERS=ac3,dca,mpegaudio

fail() { echo "build.sh: $*" >&2; exit 1; }

[ $# -ge 3 ] || fail "usage: build.sh <ffmpeg-$VERSION.tar.xz> <work folder> <target>..."
archive=$1
mkdir -p "$2"
work=$(cd "$2" && pwd)
shift 2
case "$work" in *[[:blank:]]*) fail "a blank in the work folder: $work" ;; esac
echo "$SHA256  $archive" | shasum -a 256 -c - > /dev/null || fail "not the released source: $archive"

source="$work/ffmpeg-$VERSION"
[ -f "$source/configure" ] || tar -xJf "$archive" -C "$work"

toolchain=
if [ "$*" != host ]; then
  ndk=${ANDROID_NDK:-${ANDROID_HOME:-$HOME/Library/Android/sdk}/ndk/$NDK_VERSION}
  toolchain=$(echo "$ndk"/toolchains/llvm/prebuilt/*/bin)
  [ -x "$toolchain/clang" ] || fail "no NDK $NDK_VERSION at $ndk"
fi

# FFmpeg writes its configure line and the names of its own files into the libraries. So the tools go by their names, and the
# source is a link in the folder of the build: no path of this Mac gets into the app.
build() {
  local target=$1 options
  local folder="$work/build/$target" out="$work/ffmpeg/$target"
  case "$target" in
    arm64-v8a) options=(--arch=aarch64 --cc=aarch64-linux-android$API-clang --extra-ldflags=-Wl,-z,max-page-size=16384) ;;
    x86_64) options=(--arch=x86_64 --cc=x86_64-linux-android$API-clang --x86asmexe=nasm --extra-ldflags=-Wl,-z,max-page-size=16384) ;;
    armeabi-v7a) options=(--arch=arm --cpu=armv7-a --cc=armv7a-linux-androideabi$API-clang) ;;
    # FFmpeg's assembly for 32-bit x86 is not position independent, and Android loads nothing else
    x86) options=(--arch=x86 --cc=i686-linux-android$API-clang --disable-asm) ;;
    host) options=(--cc=clang --install-name-dir=@rpath) ;;
    *) fail "unknown target $target" ;;
  esac
  if [ "$target" != host ]; then
    export PATH="$toolchain:$PATH"
    options+=(--target-os=android --enable-cross-compile --ar=llvm-ar --nm=llvm-nm --ranlib=llvm-ranlib --strip=llvm-strip)
  fi
  mkdir -p "$folder"
  cd "$folder"
  ln -sfn "../../ffmpeg-$VERSION" src
  src/configure \
    --prefix=/usr --disable-autodetect --disable-everything --disable-programs --disable-doc --disable-debug \
    --disable-avdevice --disable-avformat --disable-avfilter --disable-swscale --disable-network \
    --disable-static --enable-shared --enable-pic --enable-pthreads \
    --enable-decoder="$VIDEO,$AUDIO" --enable-parser="$PARSERS" "${options[@]}" > configure.log 2>&1 || { tail -5 ffbuild/config.log >&2; fail "$target could not be configured"; }
  grep -q '^#define FFMPEG_LICENSE "LGPL version 2.1 or later"$' config.h || fail "$target is not under the LGPL 2.1 or later"
  make -j"${JOBS:-4}" > make.log 2>&1 || { tail -30 make.log >&2; fail "$target did not build"; }
  mkdir -p "$out"
  make install DESTDIR="$out" > install.log 2>&1
  # Not into the folder of a system: <out>/include and <out>/lib
  rm -rf "$out/include" "$out/lib"
  mv "$out/usr/include" "$out/usr/lib" "$out/"
  rm -rf "$out/usr"
  echo "$target: $(ls "$out/lib" | grep -v pkgconfig | tr '\n' ' ')"
}

jobs=()
for target in "$@"; do build "$target" & jobs+=($!); done
result=0
for job in "${jobs[@]}"; do wait "$job" || result=1; done
exit $result
