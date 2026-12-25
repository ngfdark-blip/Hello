import SwiftUI
import Photos
import UIKit

enum PlatformItem: String, CaseIterable, Identifiable {
    case tiktok = "TikTok"
    case snapchat = "Snapchat"
    case instagram = "Instagram"
    case youtube = "YouTube"
    case facebook = "Facebook"
    var id: String { rawValue }
}

enum QualityOption: String, CaseIterable, Identifiable {
    case q4kMp4 = "4K MP4 (No Watermark)"
    case q1080Mp4 = "1080p MP4"
    case mp3Audio = "MP3 Audio Only"
    case photoImage = "Photo / Image"
    var id: String { rawValue }
}

final class MediaSaver {
    static let shared = MediaSaver()

    func saveMedia(from urlString: String, toPhotos: Bool, completion: @escaping (Bool, String) -> Void) {
        guard let url = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = url.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            completion(false, "لینکێ فایلی نە یێ دروستە.")
            return
        }

        URLSession.shared.downloadTask(with: url) { tempURL, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(false, "داگرتن سەرنەکەفت: \(error.localizedDescription)") }
                return
            }
            guard let tempURL = tempURL else {
                DispatchQueue.main.async { completion(false, "فایلێ کاتی نەهاتە وەرگرتن.") }
                return
            }

            let fileName = url.lastPathComponent.isEmpty ? "y7_media_\(Int(Date().timeIntervalSince1970)).mp4" : url.lastPathComponent
            let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let destURL = docsURL.appendingPathComponent(fileName)

            do {
                if FileManager.default.fileExists(atPath: destURL.path) {
                    try FileManager.default.removeItem(at: destURL)
                }
                try FileManager.default.copyItem(at: tempURL, to: destURL)
            } catch {
                DispatchQueue.main.async { completion(false, "پاشەکەوتکرنا فایلێ سەرەکی سەرنەکەفت.") }
                return
            }

            if toPhotos {
                PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                    guard status == .authorized || status == .limited else {
                        DispatchQueue.main.async { completion(false, "مۆڵەتا Photos نەهاتییە دان.") }
                        return
                    }
                    PHPhotoLibrary.shared().performChanges({
                        let ext = destURL.pathExtension.lowercased()
                        if ["jpg", "jpeg", "png", "webp", "heic"].contains(ext),
                           let img = UIImage(contentsOfFile: destURL.path) {
                            PHAssetChangeRequest.creationRequestForAsset(from: img)
                        } else {
                            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: destURL)
                        }
                    }) { success, err in
                        DispatchQueue.main.async {
                            if success {
                                completion(true, "ب سەرکەفتی چووە ناڤ Photos.")
                            } else {
                                completion(false, err?.localizedDescription ?? "خەڵەتی د پاشەکەوتکرنا Photos دا.")
                            }
                        }
                    }
                }
            } else {
                DispatchQueue.main.async {
                    guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                          let rootVC = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
                        completion(true, "فایل د Documents دا هاتە پاراستن: \(fileName)")
                        return
                    }
                    let picker = UIDocumentPickerViewController(forExporting: [destURL], asCopy: true)
                    rootVC.present(picker, animated: true)
                    completion(true, "پەنجەرا Files بۆ پاشەکەوتکرنێ ڤەبوو.")
                }
            }
        }.resume()
    }
}

struct ContentView: View {
    @State private var selectedPlatform: PlatformItem = .tiktok
    @State private var selectedQuality: QualityOption = .q4kMp4
    @State private var mediaURL: String = ""
    @State private var statusMessage: String = "لینکێ ڤیدیۆ، وێنە یان دەنگی ب دانە و فۆرماتێ هەلبژێرە."
    @State private var isBusy: Bool = false

    var body: some View {
        ZStack {
            Color(red: 0.03, green: 0.03, blue: 0.04).ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Y7 MEDIA VAULT")
                            .font(.system(size: 32, weight: .black))
                            .foregroundColor(.white)
                        Text("4K MP4 • MP3 • PHOTO • FILES • BY YUSEEF SINAN")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(red: 1.0, green: 0.16, blue: 0.24))
                    }
                    .padding(.top, 12)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(PlatformItem.allCases) { item in
                                Button {
                                    selectedPlatform = item
                                } label: {
                                    Text(item.rawValue)
                                        .font(.system(size: 15, weight: .bold))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(selectedPlatform == item ? Color(red: 1.0, green: 0.16, blue: 0.24) : Color(red: 0.11, green: 0.11, blue: 0.14))
                                        .foregroundColor(.white)
                                        .cornerRadius(14)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("لینکێ میدیایێ")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white.opacity(0.85))

                        TextField("https://...", text: $mediaURL)
                            .padding(14)
                            .background(Color(red: 0.11, green: 0.11, blue: 0.14))
                            .foregroundColor(.white)
                            .cornerRadius(14)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)

                        HStack(spacing: 10) {
                            Button {
                                if let pasted = UIPasteboard.general.string {
                                    mediaURL = pasted
                                }
                            } label: {
                                Label("Paste Link", systemImage: "doc.on.clipboard")
                                    .font(.system(size: 14, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color(red: 0.16, green: 0.16, blue: 0.20))
                                    .foregroundColor(.white)
                                    .cornerRadius(14)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("کوالیتی و فۆرمات")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white.opacity(0.85))

                        ForEach(QualityOption.allCases) { q in
                            Button {
                                selectedQuality = q
                            } label: {
                                HStack {
                                    Text(q.rawValue)
                                        .font(.system(size: 15, weight: .semibold))
                                    Spacer()
                                    Image(systemName: selectedQuality == q ? "checkmark.circle.fill" : "circle")
                                }
                                .padding(14)
                                .background(selectedQuality == q ? Color(red: 1.0, green: 0.16, blue: 0.24).opacity(0.22) : Color(red: 0.11, green: 0.11, blue: 0.14))
                                .foregroundColor(.white)
                                .cornerRadius(14)
                            }
                        }
                    }

                    VStack(spacing: 12) {
                        Button {
                            runSave(toPhotos: true)
                        } label: {
                            Text(isBusy ? "ل بەر داگرتنێ یە..." : "SAVE TO PHOTO (دگەل دەنگی)")
                                .font(.system(size: 16, weight: .black))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color(red: 1.0, green: 0.16, blue: 0.24))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                        }
                        .disabled(isBusy)

                        Button {
                            runSave(toPhotos: false)
                        } label: {
                            Text("SAVE TO FILE")
                                .font(.system(size: 16, weight: .black))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 18)
                                .background(Color(red: 0.16, green: 0.16, blue: 0.20))
                                .foregroundColor(.white)
                                .cornerRadius(16)
                        }
                        .disabled(isBusy)
                    }

                    Text(statusMessage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(red: 0.09, green: 0.09, blue: 0.11))
                        .cornerRadius(14)
                }
                .padding(18)
            }
        }
    }

    private func runSave(toPhotos: Bool) {
        isBusy = true
        statusMessage = "پشکنینا لینکێ \(selectedPlatform.rawValue) (\(selectedQuality.rawValue))..."
        MediaSaver.shared.saveMedia(from: mediaURL, toPhotos: toPhotos) { ok, msg in
            isBusy = false
            statusMessage = msg
            _ = ok
        }
    }
}
