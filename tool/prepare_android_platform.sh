#!/usr/bin/env bash
set -euo pipefail

# Generate only the missing Flutter Android platform scaffolding. The repository's
# existing Kotlin sources are deliberately preserved.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/xbox-ps5-x1-android-template"

rm -rf "$TEMPLATE"
flutter create --platforms=android --org com.example --project-name app --no-pub "$TEMPLATE"

mkdir -p "$ROOT/android/gradle"
cp -R "$TEMPLATE/android/gradle/." "$ROOT/android/gradle/"
cp "$TEMPLATE/android/gradlew" "$ROOT/android/gradlew"
cp "$TEMPLATE/android/gradlew.bat" "$ROOT/android/gradlew.bat"
cp "$TEMPLATE/android/build.gradle.kts" "$ROOT/android/build.gradle.kts"
cp "$TEMPLATE/android/settings.gradle.kts" "$ROOT/android/settings.gradle.kts"
cp "$TEMPLATE/android/gradle.properties" "$ROOT/android/gradle.properties"
cp "$TEMPLATE/android/app/build.gradle.kts" "$ROOT/android/app/build.gradle.kts"

mkdir -p "$ROOT/android/app/src/main"
cp "$TEMPLATE/android/app/src/main/AndroidManifest.xml" "$ROOT/android/app/src/main/AndroidManifest.xml"
if [ -d "$TEMPLATE/android/app/src/main/res" ]; then
  cp -R "$TEMPLATE/android/app/src/main/res" "$ROOT/android/app/src/main/"
fi

chmod +x "$ROOT/android/gradlew"
echo "Android Gradle scaffolding generated; existing Kotlin sources were preserved."
