import SwiftUI
import Photos
import UniformTypeIdentifiers

@main
struct Y7App: App {
    @State private var showSplash: Bool = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                Color.black
                    .ignoresSafeArea()

                if showSplash {
                    SplashLoadingView(isFinished: $showSplash)
                        .transition(.opacity)
                } else {
                    ContentView()
                        .transition(.opacity)
                }
            }
            .preferredColorScheme(.dark)
            .animation(.easeInOut(duration: 0.45), value: showSplash)
        }
    }
}

struct SplashLoadingView: View {
    @Binding var isFinished: Bool
    @State private var logoScale: CGFloat = 0.82
    @State private var logoOpacity: Double = 0.0
    @State private var ringRotation: Double = 0.0
    @State private var progressWidth: CGFloat = 0.0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black, Color(white: 0.07), Color.black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.14), lineWidth: 2.5)
                        .frame(width: 118, height: 118)

                    Circle()
                        .trim(from: 0.0, to: 0.65)
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [Color.white, Color.white.opacity(0.15)]),
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 118, height: 118)
                        .rotationEffect(.degrees(ringRotation))

                    Text("Y7")
                        .font(.system(size: 40, weight: .black))
                        .foregroundColor(.white)
                        .shadow(color: Color.white.opacity(0.35), radius: 12)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 6) {
                    Text("Y7 MEDIA VAULT")
                        .font(.system(size: 17, weight: .black))
                        .tracking(2.5)
                        .foregroundColor(.white)

                    Text("خەریکێ ئامادەکرنا سیستەمی یە...")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
                .opacity(logoOpacity)

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.14))
                        .frame(width: 200, height: 4)

                    Capsule()
                        .fill(Color.white)
                        .frame(width: progressWidth, height: 4)
                        .shadow(color: Color.white.opacity(0.6), radius: 6)
                }
                .opacity(logoOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.72, dampingFraction: 0.75)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }

            withAnimation(.linear(duration: 1.15).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }

            withAnimation(.easeInOut(duration: 1.5)) {
                progressWidth = 200
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.65) {
                withAnimation {
                    isFinished = false
                }
            }
        }
    }
}

struct ExtractResponse: Decodable {
    let title: String?
    let download_url: String
    let ext: String?
}

struct ContentView: View {
    // لینکێ سێرڤەرێ خۆ یێ FastAPI ل ڤێرێ دانی
    private let apiBaseURL: String = "https://your-api-domain.com"

    @State private var mediaURL: String = ""
    @State private var selectedMode: String = "4k_mp4"
    @State private var statusMessage: String = "لینکێ ڤیدیۆ یان دەنگی دانی و کوالێتیێ هەلبژێرە."
    @State private var isLoading: Bool = false
    @State private var lastDownloadedFile: URL? = nil
    @State private var showShareSheet: Bool = false

    private let modes: [(id: String, label: String, badge: String)] = [
        ("4k_mp4", "4K MP4", "ULTRA"),
        ("1080p_mp4", "1080p MP4", "HD"),
        ("mp3", "MP3 Audio", "AUDIO")
    ]

    var body: some View {
        NavigationView {
            ZStack {
                Color.black
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        // Clean Monochrome Header
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 8) {
                                    Text("Y7")
                                        .font(.system(size: 30, weight: .black))
                                        .foregroundColor(.white)

                                    Rectangle()
                                        .fill(Color.white.opacity(0.25))
                                        .frame(width: 1.5, height: 22)

                                    Text("MEDIA VAULT")
                                        .font(.system(size: 14, weight: .bold))
                                        .tracking(1.5)
                                        .foregroundColor(.white.opacity(0.85))
                                }

                                Text("TikTok • Instagram • YouTube • Snapchat • Facebook")
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.55))
                            }

                            Spacer()

                            Text("NO WATERMARK")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.8)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color.white)
                                .foregroundColor(.black)
                                .cornerRadius(9)
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
                                )
                        )

                        // Media Link Input Card
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("لینکێ ڤیدیۆ یان دەنگی", systemImage: "link")
                                    .font(.subheadline.bold())
                                    .foregroundColor(.white)

                                Spacer()

                                Button(action: pasteFromClipboard) {
                                    HStack(spacing: 5) {
                                        Image(systemName: "doc.on.clipboard")
                                        Text("Paste")
                                    }
                                    .font(.caption.bold())
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 6)
                                    .background(Color.white)
                                    .cornerRadius(9)
                                }
                            }

                            HStack(spacing: 8) {
                                TextField("https://...", text: $mediaURL)
                                    .textInputAutocapitalization(.never)
                                    .keyboardType(.URL)
                                    .foregroundColor(.white)
                                    .font(.footnote)

                                if !mediaURL.isEmpty {
                                    Button(action: { mediaURL = "" }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.white.opacity(0.5))
                                    }
                                }
                            }
                            .padding(14)
                            .background(Color.black)
                            .cornerRadius(13)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13)
                                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
                            )
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                )
                        )

                        // Quality Selector Card
                        VStack(alignment: .leading, spacing: 12) {
                            Label("هەلبژاردنا کوالێتیێ", systemImage: "sparkles")
                                .font(.subheadline.bold())
                                .foregroundColor(.white)

                            HStack(spacing: 10) {
                                ForEach(modes, id: \.id) { mode in
                                    let active = (selectedMode == mode.id)
                                    Button(action: {
                                        withAnimation(.easeInOut(duration: 0.18)) {
                                            selectedMode = mode.id
                                        }
                                    }) {
                                        VStack(spacing: 5) {
                                            Text(mode.badge)
                                                .font(.system(size: 9, weight: .black))
                                                .tracking(0.8)
                                                .foregroundColor(active ? .black.opacity(0.65) : .white.opacity(0.55))
                                            Text(mode.label)
                                                .font(.caption.bold())
                                                .foregroundColor(active ? .black : .white)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 13)
                                        .background(active ? Color.white : Color.white.opacity(0.05))
                                        .cornerRadius(13)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 13)
                                                .stroke(active ? Color.white : Color.white.opacity(0.14), lineWidth: 1)
                                        )
                                    }
                                }
                            }
                        }
                        .padding(18)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                )
                        )

                        // Primary White-on-Black Action Button
                        Button(action: {
                            Task {
                                await startExtractionAndDownload()
                            }
                        }) {
                            HStack(spacing: 10) {
                                if isLoading {
                                    ProgressView()
                                        .tint(.black)
                                } else {
                                    Image(systemName: "arrow.down.circle.fill")
                                        .font(.title3)
                                }
                                Text(isLoading ? "خەریکێ داگرتنێ یە..." : "دەست ب داگرتنێ بکە")
                                    .font(.headline.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(16)
                            .shadow(color: Color.white.opacity(0.22), radius: 12, y: 4)
                        }
                        .disabled(isLoading || mediaURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity((isLoading || mediaURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) ? 0.45 : 1.0)

                        // Save to Photos & Save to Files Actions
                        if let fileURL = lastDownloadedFile {
                            HStack(spacing: 12) {
                                Button(action: {
                                    saveVideoToPhotos(fileURL: fileURL)
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "photo.on.rectangle")
                                        Text("Save to Photos")
                                    }
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color.white.opacity(0.08))
                                    .foregroundColor(.white)
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                    )
                                }

                                Button(action: {
                                    showShareSheet = true
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "folder")
                                        Text("Save to Files")
                                    }
                                    .font(.subheadline.bold())
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color.white.opacity(0.08))
                                    .foregroundColor(.white)
                                    .cornerRadius(14)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.white.opacity(0.25), lineWidth: 1)
                                    )
                                }
                            }
                        }

                        // Status Box
                        VStack(alignment: .leading, spacing: 7) {
                            HStack(spacing: 7) {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 7, height: 7)
                                Text("ڕەوشا پڕۆسەیێ")
                                    .font(.caption.bold())
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            Text(statusMessage)
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.9))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Color.white.opacity(0.05))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                                )
                        )
                    }
                    .padding(16)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showShareSheet) {
                if let fileURL = lastDownloadedFile {
                    ShareSheet(activityItems: [fileURL])
                }
            }
        }
    }

    private func pasteFromClipboard() {
        if let copied = UIPasteboard.general.string, !copied.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            mediaURL = copied.trimmingCharacters(in: .whitespacesAndNewlines)
            statusMessage = "لینک ژ Clipboard ی هاتە لکاندن."
        } else {
            statusMessage = "چ لینکەک د Clipboard ی دا نینە."
        }
    }

    private func startExtractionAndDownload() async {
        isLoading = true
        statusMessage = "پەیوەندی دگەل سێرڤەرێ API دهێتە کرن..."

        let cleanBase = apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let extractURL = URL(string: "\(cleanBase)/extract") else {
            statusMessage = "لینکێ API یێ د کۆدی دا دروست نینە."
            isLoading = false
            return
        }

        var request = URLRequest(url: extractURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload: [String: Any] = [
            "url": mediaURL.trimmingCharacters(in: .whitespacesAndNewlines),
            "mode": selectedMode
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload)
            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResp = response as? HTTPURLResponse, (200...299).contains(httpResp.statusCode) else {
                statusMessage = "سێرڤەرێ API بەرسڤا دروست نەدا."
                isLoading = false
                return
            }

            let decoded = try JSONDecoder().decode(ExtractResponse.self, from: data)
            guard let directMediaURL = URL(string: decoded.download_url) else {
                statusMessage = "لینکێ میدیایێ نەهاتە وەرگرتن."
                isLoading = false
                return
            }

            statusMessage = "خەریکێ داگرتنا فایلی یە..."
            let (tempLocalURL, _) = try await URLSession.shared.download(from: directMediaURL)

            let fileExt = decoded.ext ?? (selectedMode == "mp3" ? "mp3" : "mp4")
            let safeTitle = (decoded.title ?? "Y7_Media")
                .replacingOccurrences(of: "/", with: "_")
                .replacingOccurrences(of: ":", with: "_")
            let targetURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(safeTitle).\(fileExt)")

            if FileManager.default.fileExists(atPath: targetURL.path) {
                try FileManager.default.removeItem(at: targetURL)
            }
            try FileManager.default.moveItem(at: tempLocalURL, to: targetURL)

            lastDownloadedFile = targetURL
            statusMessage = "ب سەرکەفتی هاتە داگرتن: \(targetURL.lastPathComponent)"
        } catch {
            statusMessage = "خەڵەتی: \(error.localizedDescription)"
        }

        isLoading = false
    }

    private func saveVideoToPhotos(fileURL: URL) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                guard status == .authorized || status == .limited else {
                    statusMessage = "مۆڵەتا Photos نەهاتییە دان."
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: fileURL)
                }) { success, error in
                    DispatchQueue.main.async {
                        if success {
                            statusMessage = "ڤیدیۆ د ناڤ Photos دا هاتە پاشەکەوتکرن."
                        } else {
                            statusMessage = "پاشەکەوتکرنا Photos سەرکەفتی نەبوو: \(error?.localizedDescription ?? "")"
                        }
                    }
                }
            }
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
