# rust-android-template

Production-ready template for Android apps with a Rust core, [UniFFI](https://mozilla.github.io/uniffi-rs/)
bindings, and a Jetpack Compose UI. Strict lint + 100% branch-coverage gates
are wired up locally and in CI.

## Stack

| Layer | Pinned version |
| --- | --- |
| Rust workspace | edition 2024, nightly pinned by `rust/rust-toolchain.toml` |
| UniFFI | `0.31.1` (proc-macro flow, no UDL, no `build.rs`) |
| cargo-ndk | CLI `4.x` invoked directly from Gradle (no third-party plugin) |
| Android Gradle Plugin | `9.2.1` |
| Gradle | `9.5.0` |
| Kotlin | `2.3.21` |
| Compose BOM | `2026.05.00` |
| AndroidX | core-ktx 1.18.0 · lifecycle 2.10.0 · activity-compose 1.13.0 |
| Material Components | `1.13.0` |
| JNA | `5.18.1` |
| NDK | `29.0.14206865` (r29) |
| compileSdk / targetSdk | `36` |
| minSdk | `26` |
| Java target | `17` (Gradle daemon JVM pinned to `21` via `gradle/gradle-daemon-jvm.properties`) |

## Forking the template

Find-and-replace these placeholders before adding real code:

| Placeholder | Where it lives |
| --- | --- |
| `renameme` | `rust/Cargo.toml`, `rust/renameme/`, `librenameme.so` references in `android/core/build.gradle` and `scripts/run-on-device.sh` |
| `com.kuenlun.renameme` | `android/app/build.gradle` (`namespace` + `applicationId`), `android/core/build.gradle` (`namespace`), Kotlin `package` declarations, `AndroidManifest.xml`, `run-on-device.sh` |
| `Renameme` | `android/settings.gradle` (root project name), `Theme.Renameme` in `themes.xml` (light + night) and `AndroidManifest.xml`, `RenamemeTheme` in `Theme.kt` and `MainActivity.kt`, `app_name` string |

## Local prerequisites

```fish
cargo install lockpick cargo-llvm-cov cargo-ndk
```

JDK 21 must be installed and auto-discoverable (e.g. `/usr/lib/jvm/java-21-openjdk`
on Arch, the JDK Android Studio bundles, or anything Gradle's auto-detect picks
up). Newer system JDKs are fine to coexist; Gradle uses the pinned 21 only for
itself.

Set Android SDK in `android/local.properties` (gitignored):

```properties
sdk.dir=/path/to/android-sdk
```

`local.properties` should only set `sdk.dir`. AGP resolves the NDK from
`<SDK>/ndk/<libs.versions.ndk>` automatically — don't pin `ndk.dir`.

Install matching SDK pieces via `sdkmanager` if they aren't already present:

```fish
sdkmanager "platforms;android-36" "build-tools;36.0.0" "ndk;29.0.14206865"
```

The pre-commit hook is wired via `core.hooksPath = .githooks`; if you cloned
fresh, run `git config core.hooksPath .githooks` once.

## Gates

- `cd rust && lockpick` — fmt, clippy, build, test (also runs on every commit)
- `cd rust && cargo cov` — open an HTML branch-coverage report
- 100% on functions, lines, and regions is enforced in CI and locally; branches
  are treated as vacuously satisfied when the workspace has none. To bypass the
  local gate temporarily: `SKIP_COVERAGE=1 git commit ...`. CI has no bypass.
- `cd android && ./gradlew lint ktfmtCheck test assembleDebug assembleRelease`
  runs the full Android gauntlet locally.

## Run on a device

```fish
./scripts/run-on-device.sh --logs        # debug + tail logcat
./scripts/run-on-device.sh --release
./scripts/run-on-device.sh -s <serial>   # pick a specific adb device
```

The debug variant uses the `.debug` applicationId suffix, so it can live
side-by-side with the release build on the same device.

## Signing & release

The template signs the `release` build type with the Android debug keystore
so `installRelease` works out-of-the-box. Production forks should swap in a
real keystore — e.g. via env vars in CI or a `~/.gradle/signing.properties`
file — by adding a dedicated `signingConfigs.release { ... }` block in
`android/app/build.gradle`.

R8 + resource shrinking are enabled for the `release` build type. The R8 keep
rules required by UniFFI / JNA live in `android/core/consumer-rules.pro` so
every module that depends on `:core` inherits them automatically.

## CI

- `.github/workflows/rust.yml` — lockpick + 100% branch coverage on
  ubuntu, macos, windows
- `.github/workflows/android.yml` — Gradle lint / ktfmt / test /
  assembleDebug / assembleRelease on JDK 21
- `.github/workflows/pr-title-linter.yml` — Conventional Commits PR titles
- `.github/dependabot.yml` — weekly bumps for cargo, gradle, github-actions

## License

Dual-licensed under either of

- Apache License, Version 2.0 (`LICENSE-APACHE`)
- MIT license (`LICENSE-MIT`)

at your option.
