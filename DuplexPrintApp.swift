import SwiftUI

@main
struct DuplexPrintApp: App {
    @StateObject private var printManager = PrintManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(printManager)
                .onOpenURL { url in
                    if url.startAccessingSecurityScopedResource() {
                        printManager.loadPDF(url: url)
                    }
                }
        }
    }
}
