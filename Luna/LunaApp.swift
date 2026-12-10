import SwiftUI
import FirebaseCore

@main
struct LunaApp: App {
    init() {
        FirebaseService.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .preferredColorScheme(.dark)
        }
    }
}
