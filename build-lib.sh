#!/bin/sh
set -eu
cd "$(dirname "$0")"

if [ ! -f float_lyric/macos/main.swift ]; then
  echo 'Missing float_lyric. Run git submodule update --init float_lyric first.' >&2
  exit 1
fi

mkdir -p build
stage=$(mktemp -d "$PWD/build/float-lyric.XXXXXX")
trap 'rm -rf "$stage"' EXIT
lib=libFloatLyric.dylib
for arch in arm64 x86_64; do
  xcrun swiftc -O -target "$arch-apple-macosx12.0" -emit-library \
    -module-name FloatLyric -module-cache-path "$PWD/build/float-lyric-module-cache" \
    -Xlinker -install_name -Xlinker "@rpath/$lib" \
    float_lyric/macos/main.swift -o "$stage/$arch.dylib"
done
xcrun lipo -create "$stage/arm64.dylib" "$stage/x86_64.dylib" -output "$stage/$lib"
codesign --force --sign - "$stage/$lib"
mv -f "$stage/$lib" "macos/$lib"
echo "Built macos/$lib (arm64, x86_64)"
