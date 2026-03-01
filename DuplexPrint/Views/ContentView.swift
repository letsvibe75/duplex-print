import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var printManager: PrintManager
    @StateObject private var localization = LocalizationManager.shared
    @State private var showFilePicker = false

    var body: some View {
        ZStack {
            // Background with gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(.systemBackground),
                    Color(.systemGray6)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                // Top navigation bar with back button (done state) and language toggle
                HStack {
                    // Back button (only shown in done state)
                    if case .done = printManager.state {
                        Button(action: { printManager.reset() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(Color.accentColor)
                                .clipShape(Circle())
                        }
                    } else {
                        Color.clear
                            .frame(width: 40, height: 40)
                    }

                    Spacer()

                    Button(action: { localization.toggleLanguage() }) {
                        Text(localization.currentLanguage == .english ? "中" : "EN")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 40, height: 40)
                            .background(Color.accentColor)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                .padding(.top)

                // Centered title
                VStack(spacing: 4) {
                    Text(localization.localize("appTitle"))
                        .font(localization.currentLanguage == .chinese ?
                            .custom("Microsoft YaHei", size: 32) :
                            .system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.accentColor)

                    Text("PDF Duplex Printing Assistant")
                        .font(.system(size: 13, weight: .regular, design: .default))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)

                Spacer()

                switch printManager.state {
                case .idle, .ready:
                    idleStateView()
                case .printingOdd:
                    loadingView(message: localization.localize("printingOddPages"))
                case .waitingFlip:
                    waitingFlipView()
                case .printingEven:
                    loadingView(message: localization.localize("printingEvenPages"))
                case .done:
                    doneView()
                }

                Spacer()

                if let errorMessage = printManager.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.white)
                        .font(.caption)
                        .padding()
                        .background(Color.red.opacity(0.8))
                        .cornerRadius(8)
                        .padding(.horizontal)
                }
            }
            .padding()
        }
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.pdf],
            onCompletion: { result in
                switch result {
                case .success(let url):
                    loadPDFWithSecurityScope(url)
                case .failure(let error):
                    print("File selection failed: \(error)")
                }
            }
        )
    }

    @ViewBuilder
    private func idleStateView() -> some View {
        VStack(spacing: 16) {
            if case .ready(_) = printManager.state {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "doc.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.accentColor)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(localization.localize("loadedFile"))
                                .font(localization.currentLanguage == .chinese ?
                                    .custom("Microsoft YaHei", size: 17) : .headline)
                                .foregroundColor(.primary)

                            Text(printManager.fileName)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }

                        Spacer()
                    }

                    Divider()

                    HStack {
                        Image(systemName: "doc")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)

                        Text("\(printManager.totalPages) \(localization.localize("totalPages"))")
                            .font(localization.currentLanguage == .chinese ?
                                .custom("Microsoft YaHei", size: 12) : .caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)

                Button(action: { printManager.startPrinting() }) {
                    HStack {
                        Image(systemName: "printer.fill")
                        Text(localization.localize("startPrinting"))
                            .font(localization.currentLanguage == .chinese ?
                                .custom("Microsoft YaHei", size: 16) :
                                .system(size: 16, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(14)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }

                Button(action: { showFilePicker = true }) {
                    Text(localization.localize("selectOtherFile"))
                        .font(localization.currentLanguage == .chinese ?
                            .custom("Microsoft YaHei", size: 16) :
                            .system(size: 16, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(12)
                        .background(Color(.systemGray6))
                        .foregroundColor(.accentColor)
                        .cornerRadius(10)
                }
            } else {
                VStack(spacing: 24) {
                    Image(systemName: "doc.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.accentColor)

                    Text(localization.localize("openFile"))
                        .font(localization.currentLanguage == .chinese ?
                            .custom("Microsoft YaHei", size: 17) : .headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)

                    Button(action: { showFilePicker = true }) {
                        HStack {
                            Image(systemName: "folder")
                            Text(localization.localize("selectPDFButton"))
                                .font(localization.currentLanguage == .chinese ?
                                    .custom("Microsoft YaHei", size: 16) :
                                    .system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
            }
        }
    }

    @ViewBuilder
    private func loadingView(message: String) -> some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)

            Text(message)
                .font(localization.currentLanguage == .chinese ?
                    .custom("Microsoft YaHei", size: 16) : .body)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }

    @ViewBuilder
    private func waitingFlipView() -> some View {
        VStack(spacing: 24) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)

            VStack(spacing: 8) {
                Text(localization.localize("pleaseFlip"))
                    .font(localization.currentLanguage == .chinese ?
                        .custom("Microsoft YaHei", size: 22) : .title2)
                    .fontWeight(localization.currentLanguage == .english ? .semibold : .regular)
                    .foregroundColor(.primary)

                Text(localization.localize("flipPaperGuide"))
                    .font(localization.currentLanguage == .chinese ?
                        .custom("Microsoft YaHei", size: 16) : .body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: { printManager.continueAfterFlip() }) {
                HStack {
                    Image(systemName: "arrowshape.right.fill")
                    Text(localization.localize("continuePrinting"))
                        .font(localization.currentLanguage == .chinese ?
                            .custom("Microsoft YaHei", size: 16) :
                            .system(size: 16, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    @ViewBuilder
    private func doneView() -> some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            VStack(spacing: 8) {
                Text(localization.localize("printComplete"))
                    .font(localization.currentLanguage == .chinese ?
                        .custom("Microsoft YaHei", size: 22) : .title2)
                    .fontWeight(localization.currentLanguage == .english ? .semibold : .regular)
                    .foregroundColor(.primary)

                Text(localization.localize("checkResult"))
                    .font(localization.currentLanguage == .chinese ?
                        .custom("Microsoft YaHei", size: 16) : .body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: { printManager.reset(); showFilePicker = true }) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text(localization.localize("printAnother"))
                        .font(localization.currentLanguage == .chinese ?
                            .custom("Microsoft YaHei", size: 16) :
                            .system(size: 16, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }

    private func loadPDFWithSecurityScope(_ url: URL) {
        print("📂 Loading PDF from file picker: \(url.path)")

        // Try to start accessing security-scoped resource (for iCloud/Files app URLs)
        let didStartAccessing = url.startAccessingSecurityScopedResource()

        if didStartAccessing {
            print("🔓 Security scoped access granted")
        } else {
            print("⚠️ Security scoped access not needed (temporary URL or standard access)")
        }

        defer {
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        do {
            // Read file data SYNCHRONOUSLY
            print("📖 Reading file data synchronously...")
            let fileData = try Data(contentsOf: url)
            print("📦 Successfully read \(fileData.count) bytes from \(url.lastPathComponent)")

            let fileName = url.lastPathComponent
            printManager.loadPDFFromData(fileData: fileData, fileName: fileName)
        } catch {
            print("❌ Error reading file data: \(error.localizedDescription)")
            printManager.errorMessage = "Cannot read file: \(error.localizedDescription)"
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(PrintManager())
}
