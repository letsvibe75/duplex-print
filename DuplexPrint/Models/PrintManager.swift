import SwiftUI
import PDFKit

enum PrintState {
    case idle
    case ready(url: URL)
    case printingOdd
    case waitingFlip
    case printingEven
    case done
}

@MainActor
class PrintManager: NSObject, ObservableObject {
    @Published var state: PrintState = .idle
    @Published var fileName: String = ""
    @Published var totalPages: Int = 0
    @Published var errorMessage: String?

    private var pdfDocument: PDFDocument?
    private var oddPagesPDF: Data?
    private var evenPagesPDF: Data?

    // Entry point for file picker - reads file data from URL and passes to loadPDFFromData
    func loadPDF(url: URL) {
        let fileName = url.lastPathComponent

        do {
            print("📂 Loading PDF from file picker: \(fileName)")
            let fileData = try Data(contentsOf: url)
            loadPDFFromData(fileData: fileData, fileName: fileName)
        } catch {
            self.errorMessage = "Cannot read file: \(error.localizedDescription)"
            print("❌ Error reading file: \(error.localizedDescription)")
        }
    }

    func loadPDFFromData(fileData: Data, fileName: String) {
        print("📦 Loading PDF from file data (\(fileData.count) bytes): \(fileName)")

        if let pdfDoc = PDFDocument(data: fileData) {
            self.pdfDocument = pdfDoc
            self.fileName = fileName
            self.totalPages = pdfDoc.pageCount
            self.state = .ready(url: URL(fileURLWithPath: fileName))
            self.errorMessage = nil
            print("✅ Successfully loaded PDF: \(fileName) with \(pdfDoc.pageCount) pages")
        } else {
            self.errorMessage = "File is not a valid PDF document."
            print("❌ Invalid PDF file format")
        }
    }

    func startPrinting() {
        guard let pdfDoc = pdfDocument else { return }

        state = .printingOdd

        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }

            let oddData = PDFProcessor.makeOddPagesPDF(doc: pdfDoc)
            self.oddPagesPDF = oddData

            DispatchQueue.main.async {
                self.printPDF(data: oddData, jobName: "DuplexPrint - Odd Pages")
                self.state = .waitingFlip
            }
        }
    }

    func continueAfterFlip() {
        guard let pdfDoc = pdfDocument else { return }

        state = .printingEven

        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }

            let evenData = PDFProcessor.makeEvenPagesPDF(doc: pdfDoc)
            self.evenPagesPDF = evenData

            DispatchQueue.main.async {
                self.printPDF(data: evenData, jobName: "DuplexPrint - Even Pages")
                self.state = .done
            }
        }
    }

    func reset() {
        state = .idle
        fileName = ""
        totalPages = 0
        errorMessage = nil
        pdfDocument = nil
        oddPagesPDF = nil
        evenPagesPDF = nil
    }

    private func printPDF(data: Data, jobName: String) {
        let printController = UIPrintInteractionController.shared
        let printInfo = UIPrintInfo(dictionary: nil)
        printInfo.outputType = .general
        printInfo.jobName = jobName

        printController.printInfo = printInfo

        // Create a temporary file if needed to improve compatibility
        if let tempURL = try? FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true).appendingPathComponent("temp.pdf") {
            try? data.write(to: tempURL)
            printController.printingItem = tempURL
        } else {
            printController.printingItem = data
        }

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            printController.present(animated: true) { [weak self] _, completed, error in
                if let error = error {
                    self?.errorMessage = "Print error: \(error.localizedDescription)"
                    print("❌ Print error: \(error)")
                } else if completed {
                    print("✅ Print completed: \(jobName)")
                } else {
                    print("⚠️ Print cancelled by user")
                }
            }
        } else {
            self.errorMessage = "Unable to access print controller. Try again."
            print("❌ Could not find root view controller for print dialog")
        }
    }
}
