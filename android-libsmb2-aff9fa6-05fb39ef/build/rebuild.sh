#!/bin/bash
# SPDX-License-Identifier: LGPL-2.1-or-later
# Android library target of nsurator-android-native/native/smb/build.sh, without the separate app JNI target.
set -euo pipefail
[ "$#" -eq 2 ] || { echo "usage: rebuild.sh libsmb2.tar.gz empty-build-directory" >&2; exit 2; }
archive=$1
mkdir -p "$2"
build=$(cd "$2" && pwd)
[ -z "$(ls -A "$build")" ] || { echo "Please choose an empty build directory" >&2; exit 2; }
ndk=${ANDROID_NDK:-${ANDROID_HOME:-$HOME/Library/Android/sdk}/ndk/28.2.13676358}
bin=$(echo "$ndk"/toolchains/llvm/prebuilt/*/bin)
[ -x "$bin/llvm-strip" ] || { echo "Set ANDROID_NDK to the NDK r28c directory" >&2; exit 2; }
mkdir "$build/src"
tar -xzf "$archive" -C "$build/src"
cp "$build/src/cmake/libsmb2.pc.cmake" "$build/src/libsmb2.pc.in"
for abi in arm64-v8a armeabi-v7a x86 x86_64; do
  dir=$build/$abi
  cmake -S "$build/src" -B "$dir" \
    -DENABLE_LIBKRB5=OFF -DENABLE_GSSAPI=OFF -DBUILD_SHARED_LIBS=ON -DENABLE_EXAMPLES=OFF -DCMAKE_BUILD_TYPE=Release \
    "-DCMAKE_TOOLCHAIN_FILE=$ndk/build/cmake/android.toolchain.cmake" "-DANDROID_ABI=$abi" \
    -DANDROID_PLATFORM=android-26 -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON
  cmake --build "$dir" --target smb2 -j3
  mkdir -p "$build/lib/$abi"
  "$bin/llvm-strip" --strip-unneeded "$dir/lib/libsmb2.so" -o "$build/lib/$abi/libsmb2.so"
done
