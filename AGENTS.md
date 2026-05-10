# Sorty - Flutter Clothing Sorting App

## Cursor Cloud specific instructions

### Overview
Sorty is a Flutter mobile app (Android/iOS) for sustainable clothing sorting. It uses Firebase (Auth, Firestore, Storage), Google Maps, TFLite ML inference, and Riverpod state management.

### Environment
- **Flutter SDK**: installed at `/opt/flutter/bin` (add to `PATH`)
- **Android SDK**: installed at `/opt/android-sdk` (set `ANDROID_HOME`)
- **Java**: OpenJDK 21 at `/usr/lib/jvm/java-21-openjdk-amd64`

Export these before running Flutter commands:
```
export PATH="/opt/flutter/bin:$PATH"
export ANDROID_HOME=/opt/android-sdk
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
```

### Key commands
| Task | Command |
|------|---------|
| Install deps | `flutter pub get` |
| Lint / analyze | `flutter analyze` |
| Run tests | `flutter test` |
| Build debug APK | `flutter build apk --debug` |

### Known caveats
- **Web build fails**: `tflite_flutter` uses `dart:ffi` which is unavailable on web. The app is mobile-only.
- **Widget test is stale**: `test/widget_test.dart` still references a "Counter" smoke test from the Flutter template, but the app has been rewritten. The test framework itself works; the test content is outdated.
- **`android/app/` is gitignored**: The directory (including `google-services.json` and `build.gradle`) is not tracked in git. A fresh clone will need these files regenerated. Run `flutter create --platforms=android .` to recreate the Android platform files, then restore `android/app/build.gradle` and `google-services.json` manually.
- **`gradle.properties` Java home**: The committed file has a macOS-specific `org.gradle.java.home` path. Override it via `~/.gradle/gradle.properties` or update the project file for your platform.
- **No Firebase emulators configured**: The app connects directly to the production Firebase project (`sorty-ec203`). Firestore security rules may be expired.
