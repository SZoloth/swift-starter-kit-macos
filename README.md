# Swift Starter Kit (macOS)

Template repo for building macOS apps with SwiftUI + Claude Code. Clone, rename, build.

macOS variant of [swift-starter-kit](https://github.com/SZoloth/swift-starter-kit) (iOS).

## Quick Start

```bash
gh repo create my-mac-app --template SZoloth/swift-starter-kit-macos --clone
cd my-mac-app

chmod +x setup.sh scripts/*.sh
./setup.sh

./scripts/new-project.sh MyAppName

./scripts/build.sh
```

## What's Included

### In the Repo

| File | Purpose |
|------|---------|
| `CLAUDE.md` | macOS rules for Claude Code — .pbxproj protection, SwiftUI conventions, session discipline |
| `project.yml` | Xcodegen config — generates .xcodeproj on demand (never committed) |
| `Sources/App/Theme.swift` | Design tokens: colors (macOS-native), typography, spacing, radii, animation curves |
| `Sources/App/DesignDials.swift` | DialKit live design tuning (debug only) |
| `Sources/App/FeatureFlags.swift` | Toggle experimental features without rebuilding |
| `docs/swiftui-patterns.md` | macOS SwiftUI reference — split views, toolbars, menus, file dialogs |
| `docs/launch-checklist.md` | App Store + DMG distribution checklist |
| `docs/gotchas.md` | Living log of platform gotchas |
| `docs/migration-checklist.md` | How to bring these pieces into an existing macOS project |
| `scripts/build.sh` | xcodegen + xcodebuild in one command |
| `scripts/test.sh` | Generate project + run all tests |
| `scripts/build-release.sh` | Build .app + create .dmg for ad-hoc distribution |
| `scripts/deploy-testflight.sh` | Archive, export, upload to TestFlight |
| `scripts/new-project.sh` | Rename the template for a new project |

### Installed by `setup.sh`

**CLI Tools** (via Homebrew):
- `xcodegen` — generate .xcodeproj from project.yml
- `swiftformat` — code formatting
- `xcode-build-server` — LSP for Cursor/Claude Code/VS Code
- `asc` — App Store Connect CLI (TestFlight, submissions, analytics)
- `greenlight` — pre-submission compliance scanner

**Agent Skills** (symlinked to `~/.claude/skills/`):
- `swiftui-pro` — SwiftUI patterns and best practices
- `swiftdata-pro` — SwiftData persistence
- `swift-concurrency-pro` — async/await patterns
- `swift-testing-pro` — Swift Testing framework
- `macos-hig` — Apple Human Interface Guidelines for macOS
- `xcode-build` — Xcode build automation
- `asc-*` — 7 App Store Connect workflow skills
- `greenlight` — pre-submission compliance skill

**MCP Server**:
- `XcodeBuildMCP` — build, run, test Xcode projects from Claude Code

## Architecture Decisions

- **Xcodegen**: .xcodeproj never in git. Eliminates merge conflicts and AI-caused .pbxproj corruption.
- **Swift Testing**: Modern `@Test` macro over XCTest. Better async, clearer failures.
- **@Observable**: Over ObservableObject. No `@Published` boilerplate, auto-tracking.
- **Theme tokens**: No hardcoded colors/spacing. Design system from day one.
- **macOS system colors**: `Color(.windowBackgroundColor)`, `Color(.controlBackgroundColor)` — native look.
- **Feature flags**: Toggle without rebuilding. Instant rollback.
- **DialKit**: Live-tune design values at runtime in debug builds. Zero cost in production.
- **Agent skills pre-installed**: Claude Code has full SwiftUI, SwiftData, concurrency, testing, HIG, and App Store knowledge out of the box.

## Migrating an Existing Project

See [docs/migration-checklist.md](docs/migration-checklist.md) for step-by-step instructions on bringing these pieces into an existing macOS project.
