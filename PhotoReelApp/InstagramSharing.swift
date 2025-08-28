import UIKit

/// Helper that shares a video file to Instagram Stories using the URL scheme.
struct InstagramSharing {
    static func shareVideoToStories(url: URL) {
        guard let data = try? Data(contentsOf: url) else { return }
        let pasteboardItems: [String: Any] = ["com.instagram.sharedSticker.backgroundVideo": data]
        UIPasteboard.general.setItems([pasteboardItems], options: [:])
        if let instagramURL = URL(string: "instagram-stories://share") {
            UIApplication.shared.open(instagramURL, options: [:], completionHandler: nil)
        }
    }
}
