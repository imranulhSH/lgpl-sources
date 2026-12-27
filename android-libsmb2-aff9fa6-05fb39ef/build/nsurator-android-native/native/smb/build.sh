#!/bin/bash
# build.sh /path/to/scratch host arm64-v8a armeabi-v7a x86 x86_64
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
build=${1:?build directory}; shift
mkdir -p "$build/src"
build=$(cd "$build" && pwd)
ndk=${ANDROID_NDK:-${ANDROID_HOME:-$HOME/Library/Android/sdk}/ndk/28.2.13676358}
tar -xzf "$here/libsmb2.tar.gz" -C "$build/src"
# SwiftPM omits the pkg-config template. The upstream CMake build has its own.
cp "$build/src/cmake/libsmb2.pc.cmake" "$build/src/libsmb2.pc.in"
for abi in "$@"; do
  dir=$build/$abi
  options=(-DENABLE_LIBKRB5=OFF -DENABLE_GSSAPI=OFF -DBUILD_SHARED_LIBS=ON -DENABLE_EXAMPLES=OFF -DCMAKE_BUILD_TYPE=Release)
  flags=(-I "$build/src/include" -I "$build/src/include/smb2" -O2 -Wall -Wextra -Werror -fPIC -fvisibility=hidden)
  if [[ $abi == host ]]; then
    dest=$root/native/host
    cc=clang
    flags+=(-I "$JAVA_HOME/include" -I "$JAVA_HOME/include/darwin" -dynamiclib -Wl,-rpath,@loader_path)
    output=libnsuveguest.dylib
  else
    bin=$(echo "$ndk"/toolchains/llvm/prebuilt/*/bin)
    case "$abi" in
      arm64-v8a) triple=aarch64-linux-android ;;
      armeabi-v7a) triple=armv7a-linux-androideabi ;;
      x86) triple=i686-linux-android ;;
      x86_64) triple=x86_64-linux-android ;;
      *) echo "Unknown ABI $abi" >&2; exit 1 ;;
    esac
    options+=("-DCMAKE_TOOLCHAIN_FILE=$ndk/build/cmake/android.toolchain.cmake" "-DANDROID_ABI=$abi"
      -DANDROID_PLATFORM=android-26 -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON)
    dest=$root/app/src/main/jniLibs/$abi
    cc=$bin/${triple}26-clang
    output=libnsuveguest.so
    flags+=(-shared -s -Wl,--no-undefined -Wl,-z,max-page-size=16384 -Wl,-soname,$output)
  fi
  cmake -S "$build/src" -B "$dir" "${options[@]}"
  cmake --build "$dir" --target smb2 -j3
  mkdir -p "$dest"
  if [[ $abi == host ]]; then
    cp -L "$dir/lib/libsmb2.dylib" "$dest/libsmb2.1.dylib"
    install_name_tool -id @rpath/libsmb2.1.dylib "$dest/libsmb2.1.dylib"
    codesign -fs - "$dest/libsmb2.1.dylib"
    "$cc" "${flags[@]}" "$here/guest.c" "$dest/libsmb2.1.dylib" -o "$dest/$output"
  else
    "$bin/llvm-strip" --strip-unneeded "$dir/lib/libsmb2.so" -o "$dest/libsmb2.so"
    "$cc" "${flags[@]}" "$here/guest.c" -L "$dest" -lsmb2 -o "$dest/$output"
  fi
done
