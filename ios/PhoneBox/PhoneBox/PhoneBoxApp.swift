import SwiftUI

@main
struct PhoneBoxApp: App {
    @StateObject private var pairing = PairingStore()
    private let permissions = LaunchPermissions()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(pairing)
                .preferredColorScheme(.dark)
                .tint(Color(red: 1.0, green: 0.62, blue: 0.24))
                // Ask for the camera and Local Network on the first launch, not when they happen to be needed.
                .onAppear { permissions.requestEverything() }
        }
    }
}
