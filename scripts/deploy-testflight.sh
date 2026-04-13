#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

PROJECT_NAME="$(grep '^name:' project.yml | awk '{print $2}')"
ARCHIVE_PATH="build/${PROJECT_NAME}.xcarchive"
EXPORT_PATH="build/export"

echo "==> Generating Xcode project..."
xcodegen generate --quiet

echo "==> Incrementing build number..."
BUILD_NUMBER=$(($(date +%s) / 60))
sed -i '' "s/CURRENT_PROJECT_VERSION: .*/CURRENT_PROJECT_VERSION: \"${BUILD_NUMBER}\"/" project.yml
xcodegen generate --quiet

echo "==> Archiving ${PROJECT_NAME} (macOS)..."
xcodebuild \
    -project "${PROJECT_NAME}.xcodeproj" \
    -scheme "${PROJECT_NAME}" \
    -destination 'generic/platform=macOS' \
    -archivePath "${ARCHIVE_PATH}" \
    -quiet \
    archive

echo "==> Exporting..."
xcodebuild \
    -exportArchive \
    -archivePath "${ARCHIVE_PATH}" \
    -exportOptionsPlist scripts/ExportOptions.plist \
    -exportPath "${EXPORT_PATH}" \
    -quiet

echo "==> Uploading to TestFlight..."
if command -v asc &>/dev/null; then
    asc upload --path "${EXPORT_PATH}/${PROJECT_NAME}.pkg"
else
    xcrun altool --upload-app \
        --file "${EXPORT_PATH}/${PROJECT_NAME}.pkg" \
        --type osx \
        --apiKey "$ASC_API_KEY" \
        --apiIssuer "$ASC_API_ISSUER"
fi

echo "==> Uploaded to TestFlight. Check App Store Connect for processing status."
