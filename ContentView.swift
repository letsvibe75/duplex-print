import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var printManager: PrintManager
    @State private var showFilePicker = false

    var body: some View {
        VStack(spacing: 20) {
            Text("双面打印助手")
                .font(.largeTitle)
                .fontWeight(.bold)

            Spacer()

            switch printManager.state {
            case .idle, .ready:
                idleStateView()
            case .printingOdd:
                loadingView(message: "正在打印奇数页...")
            case .waitingFlip:
                waitingFlipView()
            case .printingEven:
                loadingView(message: "正在打印偶数页...")
            case .done:
                doneView()
            }

            Spacer()

            if let errorMessage = printManager.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding()
            }
        }
        .padding()
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.pdf],
            onCompletion: { result in
                switch result {
                case .success(let url):
                    printManager.loadPDF(url: url)
                case .failure(let error):
                    print("文件选择失败: \(error)")
                }
            }
        )
    }

    @ViewBuilder
    private func idleStateView() -> some View {
        VStack(spacing: 16) {
            if case .ready(let url) = printManager.state {
                VStack(alignment: .leading, spacing: 8) {
                    Text("已加载文件")
                        .font(.headline)
                    Text(printManager.fileName)
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("共 \(printManager.totalPages) 页")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)

                Button(action: { printManager.startPrinting() }) {
                    Text("开始打印")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }

                Button(action: { showFilePicker = true }) {
                    Text("选择其他文件")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .foregroundColor(.blue)
                        .cornerRadius(8)
                }
            } else {
                Text("选择一个 PDF 文件开始双面打印")
                    .font(.body)
                    .foregroundColor(.gray)

                Button(action: { showFilePicker = true }) {
                    Text("选择 PDF 文件")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
        }
    }

    @ViewBuilder
    private func loadingView(message: String) -> some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text(message)
                .font(.body)
                .foregroundColor(.gray)
        }
    }

    @ViewBuilder
    private func waitingFlipView() -> some View {
        VStack(spacing: 20) {
            Image(systemName: "hand.raised.square")
                .font(.system(size: 60))
                .foregroundColor(.orange)

            Text("请翻转纸张")
                .font(.title2)
                .fontWeight(.bold)

            Text("奇数页打印完毕，请将打印好的纸张翻转后放回打印机。")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            Button(action: { printManager.continueAfterFlip() }) {
                Text("已翻纸，继续打印")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }

    @ViewBuilder
    private func doneView() -> some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)

            Text("打印完成")
                .font(.title2)
                .fontWeight(.bold)

            Text("双面打印完毕，请检查打印结果。")
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            Button(action: { printManager.reset(); showFilePicker = true }) {
                Text("打印另一个文件")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }

            Button(action: { printManager.reset() }) {
                Text("返回")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .foregroundColor(.blue)
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    ContentView()
        .environmentObject(PrintManager())
}
