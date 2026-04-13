# Migration Checklist

How to bring the macOS starter kit pieces into an existing macOS project.

## 1. Agent Tooling (zero risk, do first)

```bash
# Clone this repo temporarily, run setup
git clone https://github.com/SZoloth/swift-starter-kit-macos /tmp/macos-kit
cd /tmp/macos-kit && chmod +x setup.sh && ./setup.sh
```

This installs globally: xcodegen, swiftformat, xcode-build-server, agent skills (swiftui-pro, swift-testing-pro, etc.), and XcodeBuildMCP. No changes to your project.

## 2. SwiftFormat Config

Copy `.swiftformat` to your project root:
```bash
cp /tmp/macos-kit/.swiftformat ./
```

Optional: add a pre-commit hook or run manually with `swiftformat .`

## 3. Theme Tokens

Copy `Sources/App/Theme.swift` into your project's source directory.

Then find-and-replace hardcoded values:
- `Color(.windowBackgroundColor)` → `Theme.Colors.background`
- `.font(.title2)` → `.font(Theme.Typography.title)`
- `.padding(16)` → `.padding(Theme.Spacing.md)`
- `.cornerRadius(12)` → `.cornerRadius(Theme.Radius.md)`

Do this incrementally — one view at a time.

## 4. DialKit Live Tuning

Add the SPM dependency to your `project.yml` (or Xcode project):
```yaml
packages:
  DialKit:
    url: https://github.com/mikelikesdesign/dialkit-ios
    branch: main
```

Copy `Sources/App/DesignDials.swift` to your project.

Wrap your root view:
```swift
#if DEBUG
import DialKit
#endif

// In your App struct:
#if DEBUG
DialRoot { ContentView() }
#else
ContentView()
#endif
```

## 5. Feature Flags

Copy `Sources/App/FeatureFlags.swift`. Add your project-specific flags.

## 6. Build Scripts

Copy the scripts you need from `scripts/`:
- `build.sh` — debug build
- `test.sh` — run tests
- `build-release.sh` — DMG for ad-hoc distribution
- `deploy-testflight.sh` — TestFlight upload

Update the project name detection if your project doesn't use `project.yml`:
```bash
# Replace this line in each script:
PROJECT_NAME="$(grep '^name:' project.yml | awk '{print $2}')"
# With your hardcoded name:
PROJECT_NAME="YourApp"
```

Make executable: `chmod +x scripts/*.sh`

## 7. CLAUDE.md

Copy `CLAUDE.md` to your project root. Customize:
- Build commands (if different from scripts)
- Project-specific conventions
- Platform gotchas specific to your app

## Order of Operations

The items above are ordered by risk (lowest first). Each step is independent — you can adopt any subset.

| Step | Risk | Effort | Impact |
|------|------|--------|--------|
| 1. Agent Tooling | None | 2 min | High — skills in every session |
| 2. SwiftFormat | Low | 5 min | Medium — consistent formatting |
| 3. Theme | Low | 30 min | High — design consistency |
| 4. DialKit | Low | 15 min | Medium — faster iteration |
| 5. Feature Flags | None | 5 min | Low — future convenience |
| 6. Scripts | Low | 10 min | Medium — one-command builds |
| 7. CLAUDE.md | None | 15 min | High — better agent sessions |
