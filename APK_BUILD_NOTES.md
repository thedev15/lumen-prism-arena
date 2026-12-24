# LUMEN — Prism Arena: APK build notes

## Build environment

- JAVA_HOME: `~/workspace/tools/jdk17`
- ANDROID_HOME: `~/workspace/tools/android-sdk` (CMake 3.22.1 present at `~/workspace/tools/android-sdk/cmake/3.22.1`)
- GRADLE_USER_HOME: `~/.gradle`
- Offline local Maven mirror: `~/workspace/tools/maven-local`
- Gradle binary: `~/.gradle/wrapper/dists/gradle-9.5.0-all/aca6g93cdtcf0oapcfka748qh/gradle-9.5.0/bin/gradle`
- `GRADLE_OPTS` matches `org.gradle.jvmargs` in `android/gradle.properties`

## Build command (run from `android/`)

bash
JAVA_HOME=~/workspace/tools/jdk17 \
ANDROID_HOME=~/workspace/tools/android-sdk \
GRADLE_USER_HOME=~/.gradle \
GRADLE_OPTS="-Xms256m -Xmx1536m -XX:MaxMetaspaceSize=768m -XX:+HeapDumpOnOutOfMemoryError \
--add-exports=jdk.compiler/com.sun.tools.javac.api=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.util=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.code=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.comp=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.file=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.jvm=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.main=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.model=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.processing=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.tree=ALL-UNNAMED \
--add-exports=jdk.compiler/com.sun.tools.javac.util=ALL-UNNAMED" \
~/.gradle/wrapper/dists/gradle-9.5.0-all/aca6g93cdtcf0oapcfka748qh/gradle-9.5.0/bin/gradle \
  :app:assembleRelease --no-daemon --offline


## Status

- [x] Release build (`:app:assembleRelease --no-daemon --offline`) — **BUILD SUCCESSFUL** (63 tasks, ~2 min, fully offline, no downloads needed)
- [x] Verification (path, size, package, min/target SDK, version, signature)
- [x] Copy verified APK to `../lumen-prism-arena.apk`

## Fixes made during this build run

1. **NDK binaries had no execute bit / no symlinks.** The extracted NDK in `android-sdk/ndk/28.2.13676358` had every file as mode `0664` and the symlinks (`clang`, `clang++`, `ld.lld`, `ld`, `llvm-strip`, ...) were stored as tiny text files, so CMake failed with `clang: Permission denied`. Restored the real permissions (2186 files) and the 35 symlinks from the original `~/workspace/tools/ndk.zip` archive entries — no re-download.
2. **Keystore path.** `android/key.properties` says `storeFile=app/lumen-release.jks` (relative to `android/`), but `android/app/build.gradle.kts` resolved it relative to `android/app/`, looking for `android/app/app/lumen-release.jks`. Changed `file(...)` to `rootProject.file(...)`. Release signing now uses the project keystore.
3. **Launcher label.** `android:label` was `lumen_game`; set to `LUMEN`.

## Verification results (aapt2 + apksigner from build-tools 36.0.0)

- Built APK: `build/app/outputs/flutter-apk/app-release.apk`
- Size: 50,424,913 bytes (~48.1 MB)
- Package: `com.example.lumen_game`
- Version: versionName `1.0.0`, versionCode `1`
- minSdk 24 (Android 7.0), targetSdk 36, compileSdk 36
- Label: `LUMEN`; launch activity `com.example.lumen_game.MainActivity`
- Signature: apksigner **Verifies** — APK Signature Scheme v2: true, 1 signer
  - DN: `CN=Lumen Prism Arena, OU=Games, O=Lumen, L=Lagos, ST=Lagos, C=NG`
  - Certificate SHA-256: `f88a91e2f930bce16cb754990aa64ca954dd3fd04a80e81d4d2cc8eda3c99580`
  - RSA 2048
- SHA-256 of APK: `03824c241a2e42aa96b86c6be128aa00cee792bca1db0189f5f18665600aa76d`

## Copy

Copied to `../lumen-prism-arena.apk` (50,424,913 bytes, SHA-256 matches the built APK above).

## Tests

`flutter test`: 12 passed, 0 failed.
