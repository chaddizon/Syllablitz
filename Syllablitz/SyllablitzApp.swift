import SwiftUI

@main
struct SyllablitzApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                // The game's whole visual identity — cream backgrounds,
                // pastel tiles, black ink outlines — is a fixed design,
                // not meant to adapt to the system's Dark Mode setting.
                // Without this, ~44 places using adaptive system colors
                // (Color(.systemBackground), .secondaryLabel, etc.)
                // silently flip to dark variants on a device with Dark
                // Mode on, which is invisible in Simulator's default
                // Light Mode and in the React prototype (whose colors
                // are hardcoded and never adapt at all).
                .preferredColorScheme(.light)
        }
    }
}
