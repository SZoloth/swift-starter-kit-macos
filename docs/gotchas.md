# Platform Gotchas

Document macOS API issues here as you discover them. This prevents repeating mistakes.

Format:
```
- **macOS XX**: Description of issue and workaround
```

## Known Issues

- **macOS 14**: `Color(.windowBackgroundColor)` is the correct background for macOS windows. `Color(.systemBackground)` is iOS-only and will not compile.
- **macOS 14**: `@Observable` requires `import Observation` explicitly in each file.
- **Xcode 16**: Clean build folder (Cmd+Shift+K) when you see phantom build errors after file moves.
