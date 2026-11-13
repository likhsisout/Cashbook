#!/usr/bin/env bash
# ============================================================
# CashBook - APK Builder (Linux)
# ============================================================
#
# PERMANENT VERSION SYSTEM
# ------------------------------------------------------------
# - pubspec.yaml is NEVER modified
# - no flutter clean
# - no flutter analyze
# - no flutter pub get
# - no Dart/source changes
# - version is stored in .cashbook_version
# - Flutter gets version through:
#     --build-name
#     --build-number
# ============================================================

set -e

echo "============================================================"
echo "           CashBook - APK Builder (Linux)"
echo "============================================================"
echo ""

if [ ! -f "pubspec.yaml" ]; then
    echo "[ERROR] pubspec.yaml not found."
    echo "Put this script in the CashBook project root."
    echo ""
    exit 1
fi

if ! command -v flutter >/dev/null 2>&1; then
    if [ -f "$HOME/.bashrc" ]; then
        # shellcheck disable=SC1090
        . "$HOME/.bashrc" 2>/dev/null || true
    fi
    if [ -d "$HOME/development/flutter/bin" ]; then
        export PATH="$PATH:$HOME/development/flutter/bin"
    fi
fi

if ! command -v flutter >/dev/null 2>&1; then
    echo "[ERROR] Flutter was not found in PATH."
    echo "Make sure 'flutter --version' works."
    echo ""
    echo "To build on Linux, Flutter SDK, Android SDK, and Java (JDK) must be installed."
    echo ""
    exit 1
fi

VERSION_FILE=".cashbook_version"
FULL_VERSION=""

# ------------------------------------------------------------
# First run:
# Read initial version from pubspec.yaml.
# After that, .cashbook_version is the source of truth.
# ------------------------------------------------------------
if [ -f "$VERSION_FILE" ]; then
    FULL_VERSION=$(tr -d '\r\n' < "$VERSION_FILE")
else
    FULL_VERSION=$(grep "^version:" pubspec.yaml | sed 's/^version:[[:space:]]*//' | tr -d '\r\n')
    if [ -z "$FULL_VERSION" ]; then
        echo "[ERROR] Could not read initial version from pubspec.yaml."
        echo "Expected example:"
        echo "version: 1.0.0+1"
        echo ""
        exit 1
    fi
    echo -n "$FULL_VERSION" > "$VERSION_FILE"
fi

# ------------------------------------------------------------
# Parse current version: 1.0.0+4
# ------------------------------------------------------------
VERSION_NAME="${FULL_VERSION%%+*}"
BUILD_NUMBER="${FULL_VERSION##*+}"

if [ -z "$VERSION_NAME" ] || [ -z "$BUILD_NUMBER" ] || [ "$VERSION_NAME" = "$FULL_VERSION" ]; then
    echo ""
    echo "[ERROR] Invalid saved version."
    echo "Current value: $FULL_VERSION"
    echo ""
    echo "Required format: 1.0.0+1"
    echo "To reset the builder, delete: $VERSION_FILE"
    echo ""
    exit 1
fi

IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NAME"

if [ -z "$MAJOR" ] || [ -z "$MINOR" ] || [ -z "$PATCH" ]; then
    echo ""
    echo "[ERROR] Invalid saved version."
    echo "Current value: $FULL_VERSION"
    echo ""
    echo "Required format: 1.0.0+1"
    echo "To reset the builder, delete: $VERSION_FILE"
    echo ""
    exit 1
fi

# ------------------------------------------------------------
# Version rules:
# 1.0.0 -> 1.0.1
# 1.0.9 -> 1.1.0
# 1.9.9 -> 2.0.0
# Build number always +1
# ------------------------------------------------------------
PATCH=$((PATCH + 1))

if [ "$PATCH" -ge 10 ]; then
    PATCH=0
    MINOR=$((MINOR + 1))
fi

if [ "$MINOR" -ge 10 ]; then
    MINOR=0
    MAJOR=$((MAJOR + 1))
fi

NEW_BUILD_NUMBER=$((BUILD_NUMBER + 1))

NEW_VERSION_NAME="${MAJOR}.${MINOR}.${PATCH}"
NEW_FULL_VERSION="${NEW_VERSION_NAME}+${NEW_BUILD_NUMBER}"

echo "Current version : $FULL_VERSION"
echo "Next version    : $NEW_FULL_VERSION"
echo ""

# ------------------------------------------------------------
# Build APK.
# IMPORTANT:
# --build-name and --build-number set the Android app version.
# --no-pub prevents flutter pub get.
# ------------------------------------------------------------
echo "Building release APK..."
echo ""

if ! flutter build apk --release --no-pub --build-name="$NEW_VERSION_NAME" --build-number="$NEW_BUILD_NUMBER"; then
    echo ""
    echo "============================================================"
    echo "                      BUILD FAILED"
    echo "============================================================"
    echo "Version was NOT advanced."
    echo "Current saved version is still: $FULL_VERSION"
    echo ""
    echo "Fix the Flutter build error and run this script again."
    echo "============================================================"
    echo ""
    exit 1
fi

# ------------------------------------------------------------
# Find Flutter APK
# ------------------------------------------------------------
OUTPUT_DIR="build/app/outputs/flutter-apk"
SOURCE_APK="$OUTPUT_DIR/app-release.apk"

if [ ! -f "$SOURCE_APK" ]; then
    echo ""
    echo "[ERROR] Flutter reported success but app-release.apk was not found."
    echo "Expected: $SOURCE_APK"
    echo ""
    exit 1
fi

# ------------------------------------------------------------
# Rename APK.
# Example: CashBook-v1.0.1-build5.apk
# ------------------------------------------------------------
FINAL_NAME="CashBook-v${NEW_VERSION_NAME}-build${NEW_BUILD_NUMBER}.apk"
FINAL_APK="$OUTPUT_DIR/$FINAL_NAME"

rm -f "$FINAL_APK"
mv "$SOURCE_APK" "$FINAL_APK"

if [ ! -f "$FINAL_APK" ]; then
    echo ""
    echo "[ERROR] APK was built but rename failed."
    echo "Version was NOT advanced."
    echo ""
    exit 1
fi

# ------------------------------------------------------------
# Keep only the latest 2 builds locally
# ------------------------------------------------------------
prune_old_apks() {
    local target_dir="$1"
    if [ -d "$target_dir" ]; then
        local count=0
        while IFS= read -r apk_file; do
            [ -z "$apk_file" ] && continue
            count=$((count + 1))
            if [ "$count" -gt 2 ]; then
                rm -f "$target_dir/$apk_file"
            fi
        done < <(cd "$target_dir" && ls -t -1 CashBook-*.apk 2>/dev/null || true)
    fi
}

prune_old_apks "$OUTPUT_DIR"

if [ -d "Release" ]; then
    cp -f "$FINAL_APK" "Release/$FINAL_NAME"
    prune_old_apks "Release"
fi

# ------------------------------------------------------------
# ONLY NOW save the new version.
# Failed builds never consume a version.
# ------------------------------------------------------------
echo -n "$NEW_FULL_VERSION" > "$VERSION_FILE"

echo ""
echo "============================================================"
echo "                    BUILD COMPLETE"
echo "============================================================"
echo "Version      : v$NEW_VERSION_NAME"
echo "Build Number : $NEW_BUILD_NUMBER"
echo "APK Name     : $FINAL_NAME"
echo "Folder       : $OUTPUT_DIR"
echo "(Kept latest 2 builds locally)"
echo ""
echo "Saved version file:"
echo "$VERSION_FILE = $NEW_FULL_VERSION"
echo "============================================================"
echo ""

if command -v xdg-open >/dev/null 2>&1 && [ -n "$DISPLAY" ]; then
    xdg-open "$OUTPUT_DIR" >/dev/null 2>&1 || true
fi

exit 0
