# DuplexPrint - Xcode 项目设置指南

本指南说明如何在 Xcode 中创建 DuplexPrint 项目并集成提供的 Swift 文件。

## 第 1 步：创建 Xcode 项目

1. 打开 Xcode
2. 选择 **File > New > Project**
3. 选择 **iOS** → **App**
4. 填写项目信息：
   - **Product Name**: `DuplexPrint`
   - **Team**: 选择你的 Apple Team（可选）
   - **Organization Identifier**: `com.user`（或你的标识符）
   - **Bundle ID**: 自动生成为 `com.user.DuplexPrint`
   - **Interface**: `SwiftUI`
   - **Language**: `Swift`
5. 点击 **Next**，选择保存位置
6. 点击 **Create**

## 第 2 步：配置项目设置

### 2.1 删除默认生成的文件
项目创建后，删除以下默认文件（保留项目结构的其他部分）：
- `DuplexPrintApp.swift`（如果自动生成）
- `ContentView.swift`（如果自动生成）

### 2.2 检查部署目标
在 Xcode 左侧导航器中：
1. 选择项目 **DuplexPrint**
2. 选择 **Targets > DuplexPrint**
3. 在 **General** 标签中：
   - **Minimum Deployments** 设置为 **iOS 16.0** 或更高

### 2.3 检查 Framework 依赖
在 **Build Phases** 标签中：
1. 展开 **Link Binary With Libraries**
2. 确认以下框架存在（通常系统框架已自动添加）：
   - `PDFKit.framework`
   - `UniformTypeIdentifiers.framework`

如果缺失，点击 **+** 添加：
1. 搜索 `PDFKit`，选择并添加
2. 搜索 `UniformTypeIdentifiers`，选择并添加

## 第 3 步：添加 Swift 文件

1. 在 Xcode 中，右键点击项目文件夹（左侧导航器）
2. 选择 **Add Files to "DuplexPrint"**
3. 选择以下四个 Swift 文件：
   - `DuplexPrintApp.swift`
   - `ContentView.swift`
   - `PrintManager.swift`
   - `PDFProcessor.swift`
4. 点击 **Add**

确保每个文件都被添加到 **DuplexPrint** 目标。

## 第 4 步：配置 Info.plist

### 4.1 打开 Info.plist
在 Xcode 左侧导航器中找到 `Info.plist`，双击打开。

### 4.2 添加 PDF 文档类型配置
点击 **+** 添加新的 key-value 对：

**Key**: `Document Types`（或 `CFBundleDocumentTypes`）

点击左侧三角展开此项，然后添加以下内容：
```
Item 0 (Dictionary)
  ├─ CFBundleTypeName (String): "PDF Document"
  ├─ CFBundleTypeRole (String): "Editor"
  ├─ LSHandlerRank (String): "Default"
  └─ LSItemContentTypes (Array)
      └─ Item 0 (String): "com.adobe.pdf"
```

### 4.3 添加文件共享配置
添加或编辑以下 key-value 对：

**Key**: `LSSupportsOpeningDocumentsInPlace`
**Type**: `Boolean`
**Value**: `YES`

**Key**: `UIFileSharingEnabled`
**Type**: `Boolean`
**Value**: `YES`

### 4.4 验证 Info.plist
打开 Info.plist 的 **Source Code** 视图，确保包含以下内容：
```xml
<dict>
    ...
    <key>CFBundleDocumentTypes</key>
    <array>
        <dict>
            <key>CFBundleTypeName</key>
            <string>PDF Document</string>
            <key>CFBundleTypeRole</key>
            <string>Editor</string>
            <key>LSHandlerRank</key>
            <string>Default</string>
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
    ...
</dict>
```

## 第 5 步：编译和测试

### 5.1 编译项目
按 **Cmd + B** 或选择 **Product > Build**。

如果有编译错误：
- 检查所有 Swift 文件是否正确添加
- 确认 `import` 语句正确（应为 `import SwiftUI`, `import PDFKit` 等）
- 检查 Framework 依赖是否添加

### 5.2 运行项目
按 **Cmd + R** 或选择 **Product > Run**，选择 iPhone 模拟器。

应用启动后：
- 应显示"双面打印助手"标题
- 应有"选择 PDF 文件"按钮

### 5.3 测试文件共享
如需在真机上测试文件共享：
1. 连接 iPhone
2. 在 Xcode 中选择真机作为运行目标
3. 按 **Cmd + R** 运行
4. 在文件应用中，选择 PDF 并通过"分享"菜单打开

## 第 6 步：验证完整功能

### 测试用例 1：打开 PDF 文件
1. 点击"选择 PDF 文件"
2. 选择一个 PDF
3. 确认显示文件名和页数
4. 点击"开始打印"

### 测试用例 2：7 页 PDF（奇数）
1. 加载 7 页 PDF
2. 点击"开始打印"
3. 系统打印对话框应弹出，显示 4 页（奇数页）
4. 取消打印（或实际打印）
5. 应显示"请翻转纸张"界面
6. 点击"已翻纸，继续打印"
7. 系统打印对话框应再次弹出，显示 4 页（偶数页，带空白页）

### 测试用例 3：6 页 PDF（偶数）
1. 加载 6 页 PDF
2. 点击"开始打印"
3. 系统打印对话框应弹出，显示 3 页
4. 取消打印
5. 点击"已翻纸，继续打印"
6. 系统打印对话框应弹出，显示 3 页（无空白页）

### 测试用例 4：1 页 PDF
1. 加载 1 页 PDF
2. 点击"开始打印"
3. 系统打印对话框应弹出，显示 1 页
4. 取消打印
5. 应完成或自动处理，第二步无需显示翻纸界面

## 常见问题

### Q: 编译错误 "Module 'PDFKit' not found"
A: 确保在 **Build Phases > Link Binary With Libraries** 中添加了 `PDFKit.framework`。

### Q: "The app crashes when selecting a PDF"
A: 检查 Info.plist 是否正确配置了 `CFBundleDocumentTypes` 和 `LSSupportsOpeningDocumentsInPlace`。

### Q: 在文件应用中看不到 DuplexPrint 作为打开选项
A: 确保已在 Info.plist 中添加 `CFBundleDocumentTypes` 配置，并在项目设置中设置正确的 Bundle ID。

### Q: 汉字显示为方框
A: 这在模拟器中偶有发生。在真机上测试，或确保选择了支持中文的 SwiftUI 默认字体。

## 发布应用

若要在 App Store 上发布应用：
1. 获取 Apple Developer 账户
2. 配置 Signing & Capabilities（选择 Team）
3. 构建存档（**Product > Archive**）
4. 提交到 App Store Connect

详见 [Apple 官方文档](https://developer.apple.com/app-store/submit/)。

## 支持

如有问题，请检查：
- Xcode 版本（建议 14.0 或更高）
- iOS 部署目标（16.0+）
- Swift 版本（Xcode 会自动选择兼容版本）
- Info.plist 配置

祝你开发愉快！
