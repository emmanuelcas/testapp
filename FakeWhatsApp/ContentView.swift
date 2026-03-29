import SwiftUI

struct ContentView: View {
    @State private var badgeCount: Int = 0
    @State private var minValue: String = ""
    @State private var maxValue: String = ""
    @State private var specificValue: String = ""

    private var currentMin: Int {
        Int(minValue) ?? (UserDefaults.standard.object(forKey: "badgeMin") as? Int ?? 1)
    }

    private var currentMax: Int {
        Int(maxValue) ?? (UserDefaults.standard.object(forKey: "badgeMax") as? Int ?? 50)
    }

    var body: some View {
        VStack(spacing: 20) {
            // Badge display
            ZStack {
                Circle()
                    .fill(Color.red)
                    .frame(width: 70, height: 70)
                Text("\(badgeCount)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.top, 10)

            Divider()

            // Increment & Clear
            HStack(spacing: 16) {
                Button(action: incrementBadge) {
                    Label("Add One", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .controlSize(.large)

                Button(action: clearBadge) {
                    Label("Clear", systemImage: "xmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .controlSize(.large)
                .tint(.red)
            }

            Divider()

            // Random range
            VStack(spacing: 10) {
                Text("Random Range")
                    .font(.headline)

                HStack {
                    TextField("Min (1)", text: $minValue)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                    Text("to")
                    TextField("Max (50)", text: $maxValue)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)

                    Button("Save Range") {
                        saveRange()
                    }
                }

                Button(action: setRandomBadge) {
                    Label("Set Random", systemImage: "dice.fill")
                        .frame(maxWidth: .infinity)
                }
                .controlSize(.large)
                .tint(.orange)
            }

            Divider()

            // Set specific number
            VStack(spacing: 10) {
                Text("Set Specific Number")
                    .font(.headline)

                HStack {
                    TextField("Number", text: $specificValue)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)

                    Button("Set") {
                        if let value = Int(specificValue), value >= 0 {
                            setBadge(value)
                        }
                    }
                    .controlSize(.large)
                    .tint(.blue)
                }
            }

            Spacer()
        }
        .padding(24)
        .frame(minWidth: 350, minHeight: 400)
        .onReceive(NotificationCenter.default.publisher(for: .badgeDidChange)) { notification in
            if let count = notification.object as? Int {
                badgeCount = count
            }
        }
        .onAppear {
            // Read current badge from dock tile
            if let label = NSApp.dockTile.badgeLabel, let count = Int(label) {
                badgeCount = count
            }
            // Load saved range into text fields
            if let savedMin = UserDefaults.standard.object(forKey: "badgeMin") as? Int {
                minValue = "\(savedMin)"
            }
            if let savedMax = UserDefaults.standard.object(forKey: "badgeMax") as? Int {
                maxValue = "\(savedMax)"
            }
        }
    }

    private func incrementBadge() {
        setBadge(badgeCount + 1)
    }

    private func clearBadge() {
        setBadge(0)
    }

    private func saveRange() {
        let min = Int(minValue) ?? 1
        let max = Int(maxValue) ?? 50
        UserDefaults.standard.set(min, forKey: "badgeMin")
        UserDefaults.standard.set(max, forKey: "badgeMax")
    }

    private func setRandomBadge() {
        saveRange()
        let safeMin = min(currentMin, currentMax)
        let safeMax = max(currentMin, currentMax)
        let random = Int.random(in: safeMin...safeMax)
        setBadge(random)
    }

    private func setBadge(_ count: Int) {
        badgeCount = count
        NSApp.dockTile.badgeLabel = count > 0 ? "\(count)" : nil
    }
}
