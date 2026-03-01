import SwiftUI
import Foundation

@main
struct DuplexPrintApp: App {
    @StateObject private var printManager = PrintManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(printManager)
                .onOpenURL { url in
                    handleOpenURL(url)
                }
        }
    }

    private func handleOpenURL(_ url: URL) {
        // Handle custom URL scheme: duplexprint://
        if url.scheme == "duplexprint" {
            // Parse query parameters
            if let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
               let queryItems = components.queryItems {

                // Look for 'url' or 'file' parameter
                if let urlParam = queryItems.first(where: { $0.name == "url" })?.value,
                   let fileURL = URL(string: urlParam) {
                    loadPDFWithSecurityScope(fileURL)
                } else if let fileParam = queryItems.first(where: { $0.name == "file" })?.value,
                          let fileURL = URL(string: fileParam) {
                    loadPDFWithSecurityScope(fileURL)
                }
            }
        } else {
            // Handle file URLs from Files app or other apps
            loadPDFWithSecurityScope(url)
        }
    }

    private func loadPDFWithSecurityScope(_ url: URL) {
        // Start accessing security-scoped resource IMMEDIATELY
        let didStartAccessing = url.startAccessingSecurityScopedResource()

        defer {
            // Stop access when done
            if didStartAccessing {
                url.stopAccessingSecurityScopedResource()
            }
        }

        print("🔓 Security scoped access started: \(didStartAccessing)")

        if didStartAccessing {
            do {
                // Read file data SYNCHRONOUSLY while security access is active
                print("📖 Reading file data synchronously...")
                let fileData = try Data(contentsOf: url)
                print("📦 Successfully read \(fileData.count) bytes from \(url.lastPathComponent)")

                let fileName = url.lastPathComponent

                // Pass data to PrintManager on main thread
                DispatchQueue.main.async {
                    self.printManager.loadPDFFromData(fileData: fileData, fileName: fileName)
                }
            } catch {
                print("❌ Error reading file data: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    self.printManager.errorMessage = "Cannot read file: \(error.localizedDescription)"
                }
            }
        } else {
            DispatchQueue.main.async {
                self.printManager.errorMessage = "Unable to access PDF file. Please check file permissions."
                print("❌ Failed to start accessing security-scoped resource")
            }
        }
    }
}
