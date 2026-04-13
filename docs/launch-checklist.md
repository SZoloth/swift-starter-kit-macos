# macOS App Launch Checklist

## Before First TestFlight Build

- [ ] Bundle ID registered in Apple Developer portal
- [ ] App ID created in App Store Connect
- [ ] Provisioning profile generated (automatic signing recommended)
- [ ] `asc auth login` configured with API key
- [ ] Team ID set in Xcode signing settings

## App Store Metadata

- [ ] App name, subtitle, description
- [ ] Keywords (100 character limit)
- [ ] Screenshots (minimum 1 for macOS)
- [ ] App icon (1024x1024 for App Store)
- [ ] Privacy policy URL
- [ ] Support URL
- [ ] Category selected

## Privacy & Compliance

- [ ] App Privacy questionnaire completed in App Store Connect
- [ ] Entitlements reviewed (sandbox, network, file access)
- [ ] Third-party SDK privacy manifests included
- [ ] `greenlight scan` passes (if available for macOS)

## TestFlight

- [ ] Internal testing group created
- [ ] `./scripts/deploy-testflight.sh` succeeds
- [ ] Build appears in App Store Connect
- [ ] Test notes written for testers
- [ ] Basic smoke test on TestFlight build

## App Store Submission

- [ ] Version number incremented
- [ ] What's New text written
- [ ] All metadata reviewed
- [ ] `asc submit` or manual submission
- [ ] Monitor review status

## DMG Distribution (Non-App Store)

- [ ] `./scripts/build-release.sh` produces working DMG
- [ ] App launches after drag-to-Applications install
- [ ] Consider Developer ID signing for Gatekeeper
- [ ] Consider notarization for unsigned distribution
