# SwiftUI Patterns Reference (macOS)

Adapted from the iOS starter kit for macOS-specific patterns.

## State Management

Use `@Observable` (not ObservableObject). Inject via `.environment()`.

```swift
@Observable
final class AppState {
    var documents: [Document] = []
    var isLoading = false
}

ContentView()
    .environment(appState)

@Environment(AppState.self) private var state
```

## Window and Layout

### Split Views
```swift
HSplitView {
    SidebarView()
        .frame(minWidth: 200, idealWidth: 250)
    
    ContentView()
        .frame(minWidth: 400)
}
```

### Toolbar
```swift
.toolbar {
    ToolbarItem(placement: .primaryAction) {
        Button("Add", systemImage: "plus") { }
    }
    ToolbarItem(placement: .navigation) {
        Button("Back", systemImage: "chevron.left") { }
    }
}
```

### Menu Commands
```swift
@main
struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Document") { }
                    .keyboardShortcut("n")
            }
        }
    }
}
```

## ViewModifiers for Reusable Behavior

```swift
struct HoverHighlightModifier: ViewModifier {
    @State private var isHovered = false

    func body(content: Content) -> some View {
        content
            .background(isHovered ? Theme.Colors.accent.opacity(0.1) : .clear)
            .cornerRadius(Theme.Radius.sm)
            .onHover { isHovered = $0 }
    }
}

extension View {
    func hoverHighlight() -> some View {
        modifier(HoverHighlightModifier())
    }
}
```

## Keyboard Shortcuts

```swift
Button("Save") { save() }
    .keyboardShortcut("s")

Button("Delete") { delete() }
    .keyboardShortcut(.delete, modifiers: [])
```

## File Dialogs

```swift
func openFile() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.json]
    panel.allowsMultipleSelection = false
    
    if panel.runModal() == .OK, let url = panel.url {
        loadFile(from: url)
    }
}
```

## Drag and Drop

```swift
Text("Drop files here")
    .onDrop(of: [.fileURL], isTargeted: nil) { providers in
        // Handle dropped files
        return true
    }
```
