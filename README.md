# DuplexPrint - iOS 双面打印助手

一个 iOS 应用，帮助没有自动双面打印功能的打印机实现手动双面打印。

## 功能特性

- **智能页面分离**：自动分离 PDF 的奇数页和偶数页
- **正向+反向打印**：先打印奇数页（正序），后打印偶数页（逆序）
- **自动补白**：当奇数页比偶数页多 1 页时，自动在偶数页列表前插入空白页
- **交互式翻纸提示**：提示用户何时翻纸，防止错误
- **PDF 文件支持**：支持从文件应用或其他应用分享 PDF

## 项目结构

```
duplex-print/
├── DuplexPrintApp.swift      # 应用入口，处理 PDF 文件分享
├── ContentView.swift         # 用户界面，状态展示
├── PrintManager.swift        # 状态机 + 打印调度（ObservableObject）
├── PDFProcessor.swift        # PDF 页面提取、空白页创建
├── Info.plist                # 应用配置
└── README.md                 # 本文档
```

## 各文件说明

### DuplexPrintApp.swift
- 应用的 `@main` 入口
- 通过 `@StateObject` 创建和管理 `PrintManager`
- 处理来自其他 App 的 PDF 共享：`onOpenURL` 修饰符

### PrintManager.swift
核心的状态机和打印管理器：

**状态流转**：
```
idle → ready(url) → printingOdd → waitingFlip → printingEven → done
```

**主要方法**：
- `loadPDF(url:)` — 加载 PDF，验证文件，提取总页数
- `startPrinting()` — 启动第一轮打印（奇数页）
- `continueAfterFlip()` — 启动第二轮打印（偶数页）
- `reset()` — 重置回 idle 状态

### ContentView.swift
根据 `PrintManager` 的状态显示不同的 UI：

- **idle/ready** — 文件选择按钮、文件信息、开始打印按钮
- **printingOdd** — 加载提示
- **waitingFlip** — 翻纸指导、继续打印按钮
- **printingEven** — 加载提示
- **done** — 完成提示、重新开始或返回按钮

### PDFProcessor.swift
PDF 处理的核心逻辑：

**关键函数**：
- `makeOddPagesPDF(doc:) -> Data`
  - 提取奇数页（0-indexed: 0, 2, 4, ...）
  - 保持正序
  - 返回 PDF Data

- `makeEvenPagesPDF(doc:) -> Data`
  - 提取偶数页（0-indexed: 1, 3, 5, ...）
  - 逆序排列
  - 若奇数页 > 偶数页，在列表前插入空白页
  - 返回 PDF Data

- `createBlankPage(matching:) -> PDFPage`
  - 创建与给定页面同尺寸的空白页
  - 使用 `UIGraphicsPDFRenderer`

### Info.plist
配置文件，包含：
- `CFBundleDocumentTypes` — PDF 文件关联
- `LSSupportsOpeningDocumentsInPlace` — 支持在应用内打开文档
- `UIFileSharingEnabled` — 启用文件共享

## 打印逻辑示例

### 7 页 PDF 的处理流程

```
原始 PDF：1, 2, 3, 4, 5, 6, 7

第一步 - 打印奇数页（正序）：
  页面 0, 2, 4, 6 → 页面 1, 3, 5, 7
  打印顺序：1, 3, 5, 7（4 张纸）

第二步 - 打印偶数页（逆序，需补白）：
  原始偶数页：1, 3, 5（页面 1, 3, 5）
  补白：[空白, 2, 4, 6]
  打印顺序：6, 4, 2, 空白（4 张纸）

结果：
  纸张1 正面: 1  背面: 2
  纸张2 正面: 3  背面: 4
  纸张3 正面: 5  背面: 6
  纸张4 正面: 7  背面: 空白
```

### 6 页 PDF 的处理流程（偶数页）

```
原始 PDF：1, 2, 3, 4, 5, 6

第一步 - 打印奇数页（正序）：
  页面 0, 2, 4 → 页面 1, 3, 5
  打印顺序：1, 3, 5（3 张纸）

第二步 - 打印偶数页（逆序，无需补白）：
  原始偶数页：2, 4, 6
  不需补白（偶数总页数，奇数页 = 偶数页）
  打印顺序：6, 4, 2（3 张纸）

结果：
  纸张1 正面: 1  背面: 2
  纸张2 正面: 3  背面: 4
  纸张3 正面: 5  背面: 6
```

## Xcode 项目配置

### 创建新项目
1. 在 Xcode 中创建 iOS 应用项目
2. 选择 SwiftUI 作为界面框架

### 配置 Bundle ID 和 Deployment
- **Bundle ID**: `com.user.duplexprint`（可根据需要修改）
- **Deployment Target**: iOS 16.0 或更高
- **Device**: iPhone 或 Universal

### 添加所需 Framework
在 Xcode 的 `Frameworks, Libraries, and Embedded Content` 中确认已包含：
- `PDFKit`
- `UniformTypeIdentifiers`

这两个框架是系统框架，无需额外添加。

### 配置 Info.plist
将 `Info.plist` 文件的内容配置到项目的 Info.plist 中，或直接使用提供的文件。

关键配置项：
```xml
<key>CFBundleDocumentTypes</key>
<array>
  <dict>
    <key>CFBundleTypeName</key>
    <string>PDF Document</string>
    <key>LSItemContentTypes</key>
    <array>
      <string>com.adobe.pdf</string>
    </array>
  </dict>
</array>

<key>LSSupportsOpeningDocumentsInPlace</key>
<true/>

<key>UIFileSharingEnabled</key>
<true/>
```

## 使用方法

### 从文件应用打开 PDF
1. 在文件应用中选择 PDF 文件
2. 点击"分享"
3. 选择"DuplexPrint"
4. 应用自动打开并显示文件信息

### 手动选择 PDF
1. 打开应用
2. 点击"选择 PDF 文件"
3. 从文件选择器中选择 PDF
4. 确认文件信息后点击"开始打印"

### 打印流程
1. **选择文件** — 确认 PDF 和总页数
2. **打印奇数页** — 点击"开始打印"，系统打印对话框弹出
3. **翻纸准备** — 确认第一轮打印完毕，翻转纸张
4. **打印偶数页** — 点击"已翻纸，继续打印"，第二轮打印
5. **完成** — 应用显示完成提示

## 边界情况处理

- **1 页 PDF**：仅打印奇数页（第 1 页），第二步自动跳过
- **偶数页 PDF**：无需插入空白页，直接逆序打印偶数页
- **奇数页 PDF**：自动在偶数页列表前插入 1 页空白页
- **用户取消打印**：保持当前状态，允许重试打印

## 技术细节

### 打印实现
使用 `UIPrintInteractionController` 调用系统打印界面：
```swift
let printController = UIPrintInteractionController.shared
let printInfo = UIPrintInfo(dictionary: nil)
printInfo.outputType = .general
printInfo.jobName = "DuplexPrint"
printController.printInfo = printInfo
printController.printingItem = pdfData  // Data 类型
printController.present(animated: true) { ... }
```

### PDF 处理
- 使用 `PDFKit` 的 `PDFDocument` 和 `PDFPage`
- 页面提取：遍历文档页面，根据索引选择
- 空白页创建：使用 `UIGraphicsPDFRenderer` 创建空白内容
- 数据输出：`pdfDocument.dataRepresentation()`

### 状态管理
- 使用 `@Published` 属性供 UI 订阅
- `@MainActor` 确保 UI 更新在主线程
- 后台线程处理 PDF 操作，避免 UI 阻塞

## 验证清单

- [ ] 编译无错误和警告
- [ ] 可从文件应用分享 PDF
- [ ] 选择 7 页 PDF，第一步打印弹出系统打印对话框
- [ ] 第二步 PDF 页面顺序为：6, 4, 2, 空白（验证逆序和补白）
- [ ] 选择 6 页 PDF，第二步无空白页，逆序为 6, 4, 2
- [ ] 选择 1 页 PDF，仅显示第一步打印，第二步自动处理或隐藏
- [ ] UI 响应流畅，翻纸提示清晰
- [ ] 错误处理：如果选择非 PDF 文件或加载失败，显示错误信息

## 许可证

MIT

## 作者

DuplexPrint Team
