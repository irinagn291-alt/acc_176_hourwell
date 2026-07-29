import SwiftUI

/// Application entry point for Hourwell.
@main
struct HourwellApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    private let container: DialContainer?
    private let startupError: String?

    init() {
        do {
            container = DialContainer(store: try HourwellDataStore())
            startupError = nil
        } catch {
            container = nil
            startupError = error.localizedDescription
        }
    }

    var body: some Scene {
        WindowGroup {
            if let container {
                RootView(container: container)
            } else {
                DialEmptyState(
                    title: "Diary unavailable",
                    detail: startupError ?? "The diary store could not be opened."
                )
                .dialGround()
            }
        }
    }
}
