#!/usr/bin/env bash
# Builds every core listed in cores/cores.lock from its recorded source commit with the Android NDK,
# and places the results in kelvpad-cores/src/main/jniLibs/<abi>/lib<name>_libretro_android.so.
# Needs ANDROID_NDK_HOME pointing to NDK r28 or newer (16 KB page-size support).
#
# If a core fails to build, the old prebuilt copy from the lemuroid-cores submodule is used instead,
# so the app keeps working, and the core is marked FALLBACK in BUILT_FROM.txt. Set CORES_STRICT=1
# to fail instead.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOCK="$ROOT/cores/cores.lock"
OUT="$ROOT/kelvpad-cores/src/main/jniLibs"
PREBUILT="$ROOT/lemuroid-cores/bundled-cores/src/main/jniLibs"
WORK="${CORES_WORK_DIR:-$ROOT/build/cores-src}"
LOGS="$ROOT/build/cores-logs"
ABIS="arm64-v8a armeabi-v7a x86 x86_64"
JOBS="$(nproc)"
: "${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME to an NDK r28+ folder}"
mkdir -p "$WORK" "$LOGS" "$OUT"
: > "$OUT/BUILT_FROM.txt"
FAILED=0

fetch() { # name repo commit
  local src="$WORK/$1"
  rm -rf "$src"; mkdir -p "$src"
  git -C "$src" init -q && git -C "$src" remote add origin "$2" &&
  git -C "$src" fetch -q --depth 1 origin "$3" && git -C "$src" checkout -q FETCH_HEAD &&
  { git -C "$src" submodule update -q --init --recursive --depth 1 || true; } || return 1
  local p
  for p in "$ROOT/cores/patches/$1"/*.patch; do
    [ -f "$p" ] || continue
    echo "applying $(basename "$p")"; git -C "$src" apply "$p" || return 1
  done
}

build_ndk() { # name dir built extra
  local d="$WORK/$1/$2" abi
  # One ndk-build run per ABI: some cores' makefiles leak settings (such as melonDS's JIT) from one ABI to the next.
  for abi in $ABIS; do
    # shellcheck disable=SC2086
    "$ANDROID_NDK_HOME/ndk-build" -C "$d" -j"$JOBS" APP_ABI="$abi" APP_PLATFORM=android-23 NDK_DEBUG=0 $4 || return 1
    mkdir -p "$OUT/$abi"
    cp "$d/../libs/$abi/$3" "$OUT/$abi/lib$1_libretro_android.so" || return 1
  done
}

build_cmake() { # name dir built extra
  local s="$WORK/$1/$2"
  for abi in $ABIS; do
    local b="$WORK/$1-build-$abi"
    # shellcheck disable=SC2086
    cmake -S "$s" -B "$b" -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake" \
      -DANDROID_ABI="$abi" -DANDROID_PLATFORM=android-23 -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON $4 || return 1
    cmake --build "$b" -j"$JOBS" || return 1
    local lib; lib="$(find "$b" -name "$3" -type f | head -1)"
    [ -n "$lib" ] || { echo "no $3 found for $abi"; return 1; }
    mkdir -p "$OUT/$abi"
    cp "$lib" "$OUT/$abi/lib$1_libretro_android.so" || return 1
  done
}

while IFS='|' read -r name repo commit kind dir built extra; do
  name="$(echo $name)"; repo="$(echo $repo)"; commit="$(echo $commit)"
  kind="$(echo $kind)"; dir="$(echo $dir)"; built="$(echo $built)"; extra="$(echo ${extra:-})"
  echo "== Building $name at $commit ($kind)"
  log="$LOGS/$name.log"
  if fetch "$name" "$repo" "$commit" > "$log" 2>&1 && "build_$kind" "$name" "$dir" "$built" "$extra" >> "$log" 2>&1; then
    echo "$name $commit built-from-source" >> "$OUT/BUILT_FROM.txt"
    echo "   ok"
  else
    echo "   FAILED, last lines of the log:"; tail -n 25 "$log"
    FAILED=1
    if [ "${CORES_STRICT:-0}" != 1 ] && [ -f "$PREBUILT/arm64-v8a/lib${name}_libretro_android.so" ]; then
      for abi in $ABIS; do mkdir -p "$OUT/$abi"; cp "$PREBUILT/$abi/lib${name}_libretro_android.so" "$OUT/$abi/"; done
      echo "$name FALLBACK-prebuilt-from-lemuroid-cores" >> "$OUT/BUILT_FROM.txt"
      echo "   using the old prebuilt copy for now"
    fi
  fi
  rm -rf "$WORK/$name" "$WORK/$name"-build-*   # save disk space on CI
done < <(grep -v '^\s*#' "$LOCK" | grep -v '^\s*$')

echo; echo "Cores:"; cat "$OUT/BUILT_FROM.txt"
if [ "$FAILED" = 1 ] && [ "${CORES_STRICT:-0}" = 1 ]; then exit 1; fi
exit 0
