import PDFKit
import UIKit

struct PDFProcessor {
    static func makeOddPagesPDF(doc: PDFDocument) -> Data {
        let newDoc = PDFDocument()
        let pageCount = doc.pageCount

        // Extract pages 0, 2, 4, ... (1st, 3rd, 5th, ...)
        for i in stride(from: 0, to: pageCount, by: 2) {
            if let page = doc.page(at: i) {
                newDoc.insert(page, at: newDoc.pageCount)
            }
        }

        return newDoc.dataRepresentation() ?? Data()
    }

    static func makeEvenPagesPDF(doc: PDFDocument) -> Data {
        let newDoc = PDFDocument()
        let pageCount = doc.pageCount

        // Determine if we need a blank page
        let oddPageCount = (pageCount + 1) / 2  // ceil(pageCount / 2)
        let evenPageCount = pageCount / 2
        let needsBlankPage = oddPageCount > evenPageCount

        // If odd pages > even pages, add blank page at the beginning
        if needsBlankPage {
            if let firstPage = doc.page(at: 0) {
                let blankPage = createBlankPage(matching: firstPage)
                newDoc.insert(blankPage, at: newDoc.pageCount)
            }
        }

        // Get all even-indexed pages (0-indexed: 1, 3, 5, ...) and add in reverse order
        var evenPages: [PDFPage] = []
        for i in stride(from: 1, to: pageCount, by: 2) {
            if let page = doc.page(at: i) {
                evenPages.append(page)
            }
        }

        // Add even pages in reverse order (6, 4, 2)
        for page in evenPages.reversed() {
            newDoc.insert(page, at: newDoc.pageCount)
        }

        return newDoc.dataRepresentation() ?? Data()
    }

    static func createBlankPage(matching templatePage: PDFPage) -> PDFPage {
        let pageSize = templatePage.bounds(for: .mediaBox).size

        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))

        let pdfData = renderer.pdfData { _ in
            // Blank page - nothing to draw
        }

        if let blankDoc = PDFDocument(data: pdfData),
           let blankPage = blankDoc.page(at: 0) {
            return blankPage
        }

        // Fallback: create an empty PDFPage with the same bounds
        let emptyPage = PDFPage()
        return emptyPage
    }
}
