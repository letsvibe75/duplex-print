import Foundation

enum Language: String, CaseIterable {
    case english = "en"
    case chinese = "zh"

    var displayName: String {
        switch self {
        case .english:
            return "English"
        case .chinese:
            return "中文"
        }
    }
}

class LocalizationManager: ObservableObject {
    @Published var currentLanguage: Language {
        didSet {
            UserDefaults.standard.set(currentLanguage.rawValue, forKey: "selectedLanguage")
        }
    }

    static let shared = LocalizationManager()

    init() {
        let savedLanguage = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
        self.currentLanguage = Language(rawValue: savedLanguage) ?? .english
    }

    func localize(_ key: String) -> String {
        let translations = LocalizationStrings.allCases.first { $0.key == key }?.translations
        switch currentLanguage {
        case .english:
            return translations?[0] ?? key
        case .chinese:
            return translations?[1] ?? key
        }
    }

    func toggleLanguage() {
        currentLanguage = currentLanguage == .english ? .chinese : .english
    }
}

enum LocalizationStrings: CaseIterable {
    case appTitle
    case selectPDFButton
    case selectOtherFile
    case startPrinting
    case printingOddPages
    case pleaseFlip
    case oddPagesPrinted
    case flipPaperGuide
    case continuePrinting
    case printingEvenPages
    case printComplete
    case checkResult
    case printAnother
    case back
    case openFile
    case totalPages
    case loadedFile
    case language
    case settings

    var key: String {
        switch self {
        case .appTitle: return "appTitle"
        case .selectPDFButton: return "selectPDFButton"
        case .selectOtherFile: return "selectOtherFile"
        case .startPrinting: return "startPrinting"
        case .printingOddPages: return "printingOddPages"
        case .pleaseFlip: return "pleaseFlip"
        case .oddPagesPrinted: return "oddPagesPrinted"
        case .flipPaperGuide: return "flipPaperGuide"
        case .continuePrinting: return "continuePrinting"
        case .printingEvenPages: return "printingEvenPages"
        case .printComplete: return "printComplete"
        case .checkResult: return "checkResult"
        case .printAnother: return "printAnother"
        case .back: return "back"
        case .openFile: return "openFile"
        case .totalPages: return "totalPages"
        case .loadedFile: return "loadedFile"
        case .language: return "language"
        case .settings: return "settings"
        }
    }

    var translations: [String] {
        switch self {
        case .appTitle:
            return ["DuplexPrint", "双面打印助手"]
        case .selectPDFButton:
            return ["Select PDF File", "选择 PDF 文件"]
        case .selectOtherFile:
            return ["Select Another File", "选择其他文件"]
        case .startPrinting:
            return ["Start Printing", "开始打印"]
        case .printingOddPages:
            return ["Printing odd pages...", "正在打印奇数页..."]
        case .pleaseFlip:
            return ["Please Flip Paper", "请翻转纸张"]
        case .oddPagesPrinted:
            return ["Odd pages printed", "奇数页打印完毕"]
        case .flipPaperGuide:
            return ["Odd pages have been printed. Please flip the paper and place it back in the printer.", "奇数页打印完毕，请将打印好的纸张翻转后放回打印机。"]
        case .continuePrinting:
            return ["Paper Flipped, Continue", "已翻纸，继续打印"]
        case .printingEvenPages:
            return ["Printing even pages...", "正在打印偶数页..."]
        case .printComplete:
            return ["Printing Complete", "打印完成"]
        case .checkResult:
            return ["Duplex printing completed. Please check the result.", "双面打印完毕，请检查打印结果。"]
        case .printAnother:
            return ["Print Another File", "打印另一个文件"]
        case .back:
            return ["Back", "返回"]
        case .openFile:
            return ["Select a PDF file to start duplex printing", "选择一个 PDF 文件开始双面打印"]
        case .totalPages:
            return ["Pages", "页"]
        case .loadedFile:
            return ["Loaded File", "已加载文件"]
        case .language:
            return ["Language", "语言"]
        case .settings:
            return ["Settings", "设置"]
        }
    }
}
