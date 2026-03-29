import SwiftUI

@main
struct FakeWhatsAppApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .defaultSize(width: 400, height: 420)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let min = UserDefaults.standard.object(forKey: "badgeMin") as? Int ?? 1
        let max = UserDefaults.standard.object(forKey: "badgeMax") as? Int ?? 50
        let safeMin = Swift.min(min, max)
        let safeMax = Swift.max(min, max)
        let random = Int.random(in: safeMin...safeMax)
        NSApp.dockTile.badgeLabel = "\(random)"
        NotificationCenter.default.post(name: .badgeDidChange, object: random)
    }
}

extension Notification.Name {
    static let badgeDidChange = Notification.Name("badgeDidChange")
}
