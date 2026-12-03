import ReplayKit
import SwiftUI

// One screen with one button: Apple's own "start screen broadcast" button.
@main
struct ShowMeTestApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

struct ContentView: View {
    private let watcherID = findWatcherID()

    var body: some View {
        VStack(spacing: 28) {
            Text("Show Me test").font(.largeTitle.bold())
            if let watcherID {
                Text("1. Tap the big button.\n2. Tap the microphone so it is on.\n3. Tap Start Broadcast.\n4. Leave this app, open Settings, and talk.\n5. After 20 seconds a message pops up.")
                    .font(.title3)
                BroadcastButton(watcherID: watcherID)
                    .frame(width: 160, height: 160)
                    .background(Color.green.opacity(0.25))
                    .clipShape(Circle())
            } else {
                Text("The screen watcher is missing. It was removed when the app was installed.")
                    .font(.title3)
                    .foregroundColor(.red)
            }
        }
        .padding(24)
    }
}

// Install tools change the app's ID, so look up the watcher's real ID instead of assuming it.
private func findWatcherID() -> String? {
    guard let folder = Bundle.main.builtInPlugInsURL,
          let items = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
    else { return nil }
    return items.first { $0.pathExtension == "appex" }.flatMap { Bundle(url: $0)?.bundleIdentifier }
}

struct BroadcastButton: UIViewRepresentable {
    let watcherID: String

    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 160, height: 160))
        picker.preferredExtension = watcherID
        picker.showsMicrophoneButton = true
        return picker
    }

    func updateUIView(_ view: RPSystemBroadcastPickerView, context: Context) {}
}
