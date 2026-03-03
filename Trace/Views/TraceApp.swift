import SwiftUI
import AppKit

@main
struct TraceApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No default app window; we manage our own windows via AppDelegate.
        Settings { EmptyView() }
    }
}
