#!/usr/bin/env bash
# Builds every core listed in cores/cores.lock from its recorded source commit with the Android NDK,
# and places the results in kelvpad-cores/src/main/jniLibs/<abi>/lib<name>_libretro_android.so.
# Needs ANDROID_NDK_HOME pointing to NDK r28 or newer (16 KB page-size support).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOCK="$ROOT/cores/cores.lock"
OUT="$ROOT/kelvpad-cores/src/main/jniLibs"
WORK="${CORES_WORK_DIR:-$ROOT/build/cores-src}"
ABIS="arm64-v8a armeabi-v7a x86 x86_64"
: "${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME to an NDK r28+ folder}"
mkdir -p "$WORK"
grep -v '^\s*#' "$LOCK" | grep -v '^\s*$' | while IFS='|' read -r name repo commit jni built; do
  name="$(echo $name)"; repo="$(echo $repo)"; commit="$(echo $commit)"; jni="$(echo $jni)"; built="$(echo $built)"
  echo "== Building $name at $commit"
  src="$WORK/$name"
  rm -rf "$src"; mkdir -p "$src"
  git -C "$src" init -q
  git -C "$src" remote add origin "$repo"
  git -C "$src" fetch -q --depth 1 origin "$commit"
  git -C "$src" checkout -q FETCH_HEAD
  git -C "$src" submodule update -q --init --recursive --depth 1 || true
  "$ANDROID_NDK_HOME/ndk-build" -C "$src/$jni" -j"$(nproc)" \
    APP_ABI="$ABIS" APP_PLATFORM=android-23 NDK_DEBUG=0
  for abi in $ABIS; do
    mkdir -p "$OUT/$abi"
    cp "$src/$jni/../libs/$abi/$built" "$OUT/$abi/lib${name}_libretro_android.so"
  done
  echo "$name $commit" >> "$OUT/BUILT_FROM.txt"
done
echo "Cores built:"; ls -la "$OUT"/*/
