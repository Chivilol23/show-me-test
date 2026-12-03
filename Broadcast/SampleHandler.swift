import CoreImage
import ReplayKit

// The screen watcher. iOS runs it while the person uses other apps.
// For this test it only counts what it receives, then stops after 20 seconds and reports the
// numbers in the pop-up iOS shows when a broadcast ends. Nothing is saved or sent anywhere.
class SampleHandler: RPBroadcastSampleHandler {
    private let lock = NSLock()
    private var screens = 0
    private var micPieces = 0
    private var pictureKB = 0
    private var lastPicture = Date.distantPast
    private let imageContext = CIContext()

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) { [weak self] in self?.report() }
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with type: RPSampleBufferType) {
        switch type {
        case .video:
            lock.lock()
            screens += 1
            let due = Date().timeIntervalSince(lastPicture) > 2
            if due { lastPicture = Date() }
            lock.unlock()
            // Every 2 seconds, turn the screen into a small picture: what the real app would send.
            if due { autoreleasepool { makePicture(sampleBuffer) } }
        case .audioMic:
            lock.lock()
            micPieces += 1
            lock.unlock()
        default:
            break
        }
    }

    private func makePicture(_ sampleBuffer: CMSampleBuffer) {
        guard let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let image = CIImage(cvPixelBuffer: pixels)
        let scale = min(1, 1280 / max(image.extent.width, image.extent.height))
        let small = image.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        guard let jpeg = imageContext.jpegRepresentation(of: small, colorSpace: CGColorSpaceCreateDeviceRGB()) else { return }
        lock.lock()
        pictureKB = jpeg.count / 1024
        lock.unlock()
    }

    private func report() {
        lock.lock()
        let message = "Test result: screen frames \(screens), last picture \(pictureKB) KB, microphone pieces \(micPieces)."
        lock.unlock()
        finishBroadcastWithError(NSError(
            domain: "ShowMeTest", code: 1, userInfo: [NSLocalizedDescriptionKey: message]))
    }
}
