# CLAUDE.md — macOS Starter Kit

## Project Type

Native macOS app built with SwiftUI. Uses xcodegen for project generation (no .xcodeproj in git).

## Critical Rules

### Never Touch These Files
- **NEVER modify .pbxproj files** — xcodegen regenerates them from `project.yml`
- **NEVER modify .xcodeproj/** — run `xcodegen` to regenerate after changing `project.yml`
- If you create a new .swift file, add it to the appropriate `sources` path in `project.yml` only if it's outside the default glob. Files under `Sources/` are auto-included.

### Build Workflow
```bash
# Generate + build (always use this, not raw xcodebuild)
./scripts/build.sh

# Run tests
./scripts/test.sh

# Build DMG for ad-hoc distribution
./scripts/build-release.sh

# Deploy to TestFlight
./scripts/deploy-testflight.sh
```

### After Every Change
1. Run `./scripts/build.sh` to verify compilation
2. If build fails, fix immediately before moving on
3. For UI changes, run on macOS to verify visually

## SwiftUI Conventions

### Architecture
- Use `@Observable` classes for state (not ObservableObject/Published)
- Inject state via `.environment()`, access via `@Environment`
- One state container per feature domain (e.g., `ChatState`, `SettingsState`)
- ViewModifiers for reusable behavior composition

### View Structure
```swift
struct FeatureView: View {
    @Environment(FeatureState.self) private var state

    var body: some View {
        // View code
    }
}
```

### Performance
- Use `LazyVStack` / `LazyHStack` for lists, not `VStack` inside `ScrollView`
- Profile with Instruments early — don't wait until the end
- Avoid recomputing `body` unnecessarily: keep view structs small and focused
- Use `EquatableView` or `@State` to prevent cascading redraws

### Naming
- Views: `NounView` (e.g., `ProfileView`, `SettingsView`)
- State: `NounState` (e.g., `ProfileState`)
- Modifiers: descriptive verb (e.g., `.keyboardAwareScrolling()`)
- Files match type names: `ProfileView.swift`, `ProfileState.swift`

## Design Tokens

Use `Theme.swift` for all design values. Never hardcode colors, spacing, or typography.

```swift
Text("Title")
    .font(Theme.Typography.title)
    .foregroundStyle(Theme.Colors.primary)
    .padding(Theme.Spacing.md)
```

### macOS System Colors
The theme uses macOS-native colors:
- `Theme.Colors.background` → `Color(.windowBackgroundColor)`
- `Theme.Colors.secondaryBackground` → `Color(.controlBackgroundColor)`
- `Theme.Colors.separator` → `Color(.separatorColor)`

## Feature Flags

Use `FeatureFlags.swift` for experimental code:
```swift
enum FeatureFlags {
    static let newOnboarding = false
    static let experimentalAnimation = false
}
```
Toggle without rebuilding. Roll back instantly when something breaks.

## DialKit (Live Design Tuning)

DialKit provides a runtime tuning overlay for design values without recompiling.

### How it works
- `DesignDials.swift` defines tunable properties and controls
- `DialRoot` wraps the app's root view (already set up in `StarterApp.swift`)
- Tap the FAB in the running app to open the tuning drawer
- Adjust values live, see changes immediately

### Adding new dials
```swift
struct ThemeDials: Codable, Equatable {
    var cornerRadius: Double = 12
    var newProperty: Double = 8
}

// Add a control:
.slider("newProperty", keyPath: \.newProperty, label: "New Property", range: 0...32)
```

### Control types
- `.slider("key", keyPath:, label:, range:)` — numeric values
- `.toggle("key", keyPath:)` — boolean on/off
- `.text("key", keyPath:)` — string values
- `.color("key", keyPath:)` — color picker
- `.select("key", keyPath:, options:)` — pick from options
- `.spring("key", keyPath:)` — spring animation parameters
- `.transition("key", keyPath:)` — transition config

### Reading dial values in views
```swift
#if DEBUG
Text("Hello")
    .cornerRadius(themeDials.values.cornerRadius)
    .padding(themeDials.values.spacing)
#else
Text("Hello")
    .cornerRadius(Theme.Radius.md)
    .padding(Theme.Spacing.md)
#endif
```

### Production builds
DialKit is wrapped in `#if DEBUG` — compiles out entirely in release builds. Zero binary impact.

## Debug Logging

```swift
import os
private let logger = Logger(subsystem: Bundle.main.bundleIdentifier!, category: "FeatureName")

logger.debug("Loading data: \(items.count) items")
logger.error("Failed to fetch: \(error.localizedDescription)")
```

## Platform Gotchas

See `docs/gotchas.md` for the living list. Common ones:

- **macOS 14**: `Color(.windowBackgroundColor)` is the correct background, not `Color(.systemBackground)` (iOS-only)
- **macOS**: `HSplitView` and `VSplitView` for resizable panes, not `HStack` with manual dividers
- **macOS**: Use `.toolbar` for window toolbar items, `.commands` for menu bar items

## Session Discipline

1. Keep conversations focused on single components. Don't ask to "refactor the whole app."
2. Test after every change — clean build, run on device, verify in console.
3. End major sessions with a note in `docs/gotchas.md` explaining what broke, how it was fixed, and rollback steps.

## Dependencies

Managed via Swift Package Manager in `project.yml`. To add a dependency:

1. Add to the `packages` section in `project.yml`
2. Add to the target's `dependencies` array
3. Run `xcodegen` to regenerate the project
4. Never edit Package.resolved manually

## Testing

- Test files live in `Tests/AppTests/`
- Use Swift Testing framework (`import Testing`, `@Test` macro) — not XCTest for new tests
- Bug fixing: write a failing test FIRST, then fix the bug
- Run `./scripts/test.sh` before every commit

## Available Agent Skills

These are installed globally at `~/.claude/skills/` and available in every macOS project:

| Skill | What It Provides |
|-------|-----------------|
| `swiftui-pro` | SwiftUI patterns, view lifecycle, navigation, layout, animation |
| `swiftdata-pro` | SwiftData models, queries, migrations, CloudKit sync |
| `swift-concurrency-pro` | async/await, actors, structured concurrency, Sendable |
| `swift-testing-pro` | @Test macro, parameterized tests, Swift Testing best practices |
| `macos-hig` | Apple HIG rules for macOS — windows, menus, toolbars, accessibility |
| `xcode-build` | xcodebuild commands, schemes, configurations, signing |
| `asc-cli-usage` | App Store Connect CLI reference |
| `asc-testflight-orchestration` | TestFlight workflow automation |
| `asc-release-flow` | App Store release management |
| `asc-submission-health` | Pre-submission validation |
| `asc-signing-setup` | Code signing and provisioning |
| `greenlight` | Pre-submission compliance scanning |

## MCP: XcodeBuildMCP

If configured, XcodeBuildMCP provides build/run/test capabilities directly from Claude Code:
- Build the project without leaving the conversation
- Run the app
- Execute tests and read results
- Read build errors with full context

## App Store Submission

See `docs/launch-checklist.md` for the full checklist. Key tools:
- `asc` CLI for TestFlight builds and App Store submissions
- `greenlight` for pre-submission compliance scanning
- Run `greenlight scan` before every submission to catch rejection risks
