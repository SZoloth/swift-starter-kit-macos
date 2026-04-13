#!/bin/bash
set -euo pipefail

if [ $# -eq 0 ]; then
    echo "Usage: ./scripts/new-project.sh MyAppName"
    echo ""
    echo "Example: ./scripts/new-project.sh Keyframe"
    echo "  - Renames StarterApp -> Keyframe everywhere"
    echo "  - Updates bundle ID to com.samzoloth.keyframe"
    echo "  - Renames source files"
    echo "  - Regenerates Xcode project"
    exit 1
fi

APP_NAME="$1"
APP_NAME_LOWER="$(echo "$APP_NAME" | tr '[:upper:]' '[:lower:]')"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR"

echo "==> Renaming StarterApp -> $APP_NAME"

if [ -f "Sources/App/StarterApp.swift" ]; then
    mv "Sources/App/StarterApp.swift" "Sources/App/${APP_NAME}App.swift"
    echo "  Renamed StarterApp.swift -> ${APP_NAME}App.swift"
fi

if [ -f "Sources/App/Resources/StarterApp.entitlements" ]; then
    mv "Sources/App/Resources/StarterApp.entitlements" "Sources/App/Resources/${APP_NAME}.entitlements"
    echo "  Renamed StarterApp.entitlements -> ${APP_NAME}.entitlements"
fi

for file in \
    "Sources/App/${APP_NAME}App.swift" \
    "Sources/App/ContentView.swift" \
    "Sources/App/Resources/${APP_NAME}.entitlements" \
    "project.yml" \
    "CLAUDE.md" \
    "README.md" \
    "scripts/build.sh" \
    "scripts/test.sh" \
    "scripts/deploy-testflight.sh" \
    "scripts/build-release.sh" \
    "setup.sh"
do
    if [ -f "$file" ]; then
        sed -i '' "s/StarterApp/${APP_NAME}/g" "$file"
        sed -i '' "s/starterapp/${APP_NAME_LOWER}/g" "$file"
        echo "  Updated $file"
    fi
done

sed -i '' "s/com\.samzoloth\.${APP_NAME_LOWER}/com.samzoloth.${APP_NAME_LOWER}/g" project.yml

echo ""
echo "==> Generating Xcode project..."
if command -v xcodegen &>/dev/null; then
    xcodegen generate --quiet
    echo "[ok] ${APP_NAME}.xcodeproj generated"

    if command -v xcode-build-server &>/dev/null; then
        xcode-build-server config -scheme "$APP_NAME" -project "${APP_NAME}.xcodeproj" 2>/dev/null || true
    fi
else
    echo "[info] Install xcodegen first: brew install xcodegen"
fi

echo ""
echo "==> Done! Next steps:"
echo "  1. Open ${APP_NAME}.xcodeproj in Xcode to set signing"
echo "  2. ./scripts/build.sh"
echo "  3. Start building!"
