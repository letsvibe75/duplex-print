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

    func loadPDF(url: URL) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            guard let pdfDoc = PDFDocument(url: url) else {
                self.errorMessage = "无法加载 PDF 文件"
                return
            }

            self.pdfDocument = pdfDoc
            self.fileName = url.lastPathComponent
            self.totalPages = pdfDoc.pageCount
            self.state = .ready(url: url)
            self.errorMessage = nil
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
        printController.printingItem = data

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootViewController = window.rootViewController {
            printController.present(animated: true) { [weak self] _, completed, error in
                if let error = error {
                    self?.errorMessage = "打印出错: \(error.localizedDescription)"
                }
            }
        }
    }
}
