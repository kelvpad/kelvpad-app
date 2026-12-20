// Kelvpad: emulator cores built from source by scripts/build-cores.sh (see cores/cores.lock).
// The .so files in src/main/jniLibs are build outputs and are not stored in git.
plugins {
    id("com.android.library")
}

android {
    namespace = "site.kelvpad.cores"
}
