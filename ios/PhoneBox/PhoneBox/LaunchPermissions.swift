import AVFoundation
import Network

/// iOS shows each permission prompt only once, and only when something really needs it, so PhoneBox asks for
/// everything it uses as soon as it opens: the camera for the pairing QR code, and Local Network for talking to
/// the desktop agent.
///
/// A Bonjour browse counts as local network use, so starting one makes iOS show its Local Network prompt on the
/// first launch — before the first pairing, which is exactly when the answer still matters: without it every
/// request to a LAN address fails later.
final class LaunchPermissions {
    /// One browse per process: the prompt appears the moment the browse starts, and the browse is stopped again
    /// afterwards so it doesn't scan for a service nobody publishes.
    private static var browser: NWBrowser?
    private var asked = false

    func requestEverything() {
        guard !asked else { return }
        asked = true

        // The camera is only asked about while the system has no answer yet, so a re-prompt never happens.
        if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { _ in }
        }

        startLocalNetworkPrompt()
    }

    private func startLocalNetworkPrompt() {
        Self.browser?.cancel()
        let browser = NWBrowser(for: .bonjour(type: "_phonebox._tcp", domain: nil), using: .tcp)
        browser.start(queue: .main)
        Self.browser = browser
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
            if Self.browser === browser {
                browser.cancel()
                Self.browser = nil
            }
        }
    }
}
