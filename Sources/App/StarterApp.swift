import SwiftUI

#if DEBUG
import DialKit
#endif

@main
struct StarterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                #if DEBUG
                .overlay { DialRoot() }
                #endif
        }
    }
}
