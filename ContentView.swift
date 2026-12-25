import SwiftUI
import Photos
import UniformTypeIdentifiers

@main
struct Y7App: App {
    @State private var showSplash: Bool = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                Color(hex: "070709")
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
    @State private var logoScale: CGFloat = 0.78
    @State private var logoOpacity: Double = 0.0
    @State private var ringRotation: Double = 0.0
    @State private var progressWidth: CGFloat = 0.0

    var body: some View {
        ZStack {
            Color(hex: "070709")
                .ignoresSafeArea()

            RadialGradient(
                gradient: Gradient(colors: [
                    Color.red.opacity(0.22),
                    Color.clear
                ]),
                center: .center,
                startRadius: 10,
                endRadius: 230
            )
            .ignoresSafeArea()

            VStack(spacing: 22) {
                ZStack {
                    Circle()
                        .stroke(Color.red.opacity(0.20), lineWidth: 3)
                        .frame(width: 112, height: 112)

                    Circle()
                        .trim(from: 0.0, to: 0.68)
                        .stroke(
                            AngularGradient(
                                gradient: Gradient(colors: [Color.red, Color.red.opacity(0.1)]),
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 3.5, lineCap: .round)
                        )
                        .frame(width: 112, height: 112)
                        .rotationEffect(.degrees(ringRotation))

                    Text("Y7")
                        .font(.system(size: 38, weight: .black))
                        .foregroundColor(.white)
                        .shadow(color: Color.red.opacity(0.75), radius: 14)
                }
                .scaleEffect(logoScale)
                .opacity(logoOpacity)

                VStack(spacing: 6) {
                    Text("Y7 MEDIA VAULT")
                        .font(.system(size: 16, weight: .heavy))
                        .tracking(2)
                        .foregroundColor(.white)

                    Text("خەریکێ ئامادەکرنا سیستەمی یە...")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.65))
                }
                .opacity(logoOpacity)

                // Smooth Progress Bar
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 190, height: 5)

                    Capsule()
                        .fill(Color.red)
                        .frame(width: progressWidth, height: 5)
                        .shadow(color: Color.red.opacity(0.7), radius: 6)
                }
                .opacity(logoOpacity)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.72)) {
                logoScale = 1.0
                logoOpacity = 1.0
            }

            withAnimation(.linear(duration: 1.1).repeatForever(autoreverses: false)) {
                ringRotation = 360
            }

            withAnimation(.easeInOut(duration: 1.5)) {
                progressWidth = 190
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
    @State private var apiBaseURL: String = "https://your-api-domain.com"
    @State private var mediaURL: String = ""
    @State private var selectedMode: String = "4k_mp4"
    @State private var statusMessage: String = "ئامادەیە بۆ داگرتنا میدیایێ (بێی واترماڕک)"
    @State private var isLoading: Bool = false
    @State private var lastDownloadedFile: URL? = nil
    @State private var showShareSheet: Bool = false

    private let modes: [(id: String, label: String)] = [
        ("4k_mp4", "4K MP4"),
        ("1080p_mp4", "1080p MP4"),
        ("mp3", "MP3 Audio")
    ]

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "070709")
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Y7")
                                    .font(.system(size: 26, weight: .black))
                                    .foregroundColor(.white)
                                Text("MEDIA VAULT")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.red)
                                Spacer()
                                Text("Y7_KRD")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(Color.red.opacity(0.2))
                                    .foregroundColor(.red)
                                    .cornerRadius(8)
                            }
                            Text("TikTok • Instagram • YouTube • Snapchat • Facebook")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("لینکێ سێرڤەرێ API (FastAPI)")
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                            TextField("https://...", text: $apiBaseURL)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.URL)
                                .padding(12)
                                .background(Color.white.opacity(0.06))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.red.opacity(0.35), lineWidth: 1)
                                )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("لینکێ ڤیدیۆ یان دەنگی")
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                            TextField("لینکێ ڤیدیۆیێ ل ڤێرێ دانی...", text: $mediaURL)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.URL)
                                .padding(12)
                                .background(Color.white.opacity(0.06))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.red.opacity(0.35), lineWidth: 1)
                                )
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("هەلبژاردنا جۆر و کوالێتیێ")
                                .font(.subheadline.bold())
                                .foregroundColor(.white)
                            HStack(spacing: 10) {
                                ForEach(modes, id: \.id) { mode in
                                    Button(action: {
                                        selectedMode = mode.id
                                    }) {
                                        Text(mode.label)
                                            .font(.footnote.bold())
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 10)
                                            .background(selectedMode == mode.id ? Color.red : Color.white.opacity(0.07))
                                            .foregroundColor(.white)
                                            .cornerRadius(10)
                                    }
                                }
                            }
                        }

                        Button(action: {
                            Task {
                                await startExtractionAndDownload()
                            }
                        }) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .tint(.white)
                                }
                                Text(isLoading ? "خەریکێ داگرتنێ یە..." : "دەست ب داگرتنێ بکە")
                                    .font(.headline.bold())
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                        }
                        .disabled(isLoading || mediaURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                        if let fileURL = lastDownloadedFile {
                            HStack(spacing: 12) {
                                Button(action: {
                                    saveVideoToPhotos(fileURL: fileURL)
                                }) {
                                    Label("Save to Photos", systemImage: "photo.on.rectangle")
                                        .font(.subheadline.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(Color.white.opacity(0.1))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }

                                Button(action: {
                                    showShareSheet = true
                                }) {
                                    Label("Save to Files", systemImage: "folder")
                                        .font(.subheadline.bold())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(Color.white.opacity(0.1))
                                        .foregroundColor(.white)
                                        .cornerRadius(12)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("ڕەوشا پڕۆسەیێ")
                                .font(.caption.bold())
                                .foregroundColor(.red)
                            Text(statusMessage)
                                .font(.footnote)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                    }
                    .padding(18)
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

    private func startExtractionAndDownload() async {
        isLoading = true
        statusMessage = "پەیوەندی دگەل سێرڤەرێ API دهێتە کرن..."

        let cleanBase = apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        guard let extractURL = URL(string: "\(cleanBase)/extract") else {
            statusMessage = "لینکێ API یێ دروست نینە."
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

extension Color {
    init(hex: String) {
        let hexSanitized = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
