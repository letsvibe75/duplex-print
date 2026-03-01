# DuplexPrint 项目索引

## 🚀 快速导航

### 新手入门
1. **先读这个**: [README.md](README.md) — 功能概述和使用指南
2. **然后**: [SETUP.md](SETUP.md) — 在 Xcode 中配置项目
3. **深入了解**: [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) — 实现细节

### 开发者指南
- [源代码文件结构](#源代码文件)
- [核心算法说明](#核心算法)
- [状态机设计](#状态机)

---

## 📂 项目文件

### 源代码文件

#### [DuplexPrintApp.swift](DuplexPrintApp.swift)
**用途**: App 入口和文件分享处理
**关键代码**:
- `@main` App 定义
- `onOpenURL` 处理 PDF 分享
- `@StateObject` 创建 PrintManager

**涉及框架**: SwiftUI

---

#### [PrintManager.swift](PrintManager.swift)
**用途**: 状态管理和打印编排（核心业务逻辑）
**关键组件**:
- `PrintState` 枚举：idle → ready → printingOdd → waitingFlip → printingEven → done
- `PrintManager` 类：@MainActor、@Published 属性
- 方法：loadPDF()、startPrinting()、continueAfterFlip()、reset()

**特点**:
- 后台线程处理 PDF，避免 UI 阻塞
- 错误消息展示
- 两轮打印调度

**涉及框架**: SwiftUI、PDFKit

---

#### [PDFProcessor.swift](PDFProcessor.swift)
**用途**: PDF 页面提取、逆序、补白（PDF 处理算法）
**关键函数**:
- `makeOddPagesPDF(doc:)` — 提取奇数页（正序）
- `makeEvenPagesPDF(doc:)` — 提取偶数页（逆序）+ 智能补白
- `createBlankPage(matching:)` — 创建同尺寸空白页

**算法说明**:
```swift
// 奇数页：提取索引 0, 2, 4, ... (1st, 3rd, 5th, ...)
// 偶数页：提取索引 1, 3, 5, ... (2nd, 4th, 6th, ...)
// 如果 oddCount > evenCount，在偶数页前插入空白
// 偶数页逆序排列
```

**涉及框架**: PDFKit、UIKit

---

#### [ContentView.swift](ContentView.swift)
**用途**: 用户界面（根据 PrintManager 状态动态渲染）
**UI 状态**:
- `idle/ready` — 文件选择 + 信息 + 开始按钮
- `printingOdd` — 加载动画
- `waitingFlip` — 翻纸指导 + 继续按钮
- `printingEven` — 加载动画
- `done` — 完成提示 + 重新开始选项

**关键特性**:
- `@EnvironmentObject` 接收 PrintManager
- `@State` 管理文件选择器状态
- `fileImporter` 支持 PDF 选择
- 中文本地化

**涉及框架**: SwiftUI、UniformTypeIdentifiers

---

### 配置文件

#### [Info.plist](Info.plist)
**用途**: iOS 应用配置
**关键配置**:
- `CFBundleDocumentTypes` — 注册 PDF 文件支持
- `LSSupportsOpeningDocumentsInPlace` — 允许在应用内打开
- `UIFileSharingEnabled` — 文件共享支持

---

### 文档文件

#### [README.md](README.md)
**内容**: 完整用户和开发者文档
- 功能特性和原理
- 项目结构说明
- 每个文件的职责
- 7 页 PDF 打印流程示例
- 边界情况处理
- Xcode 项目配置
- 使用方法
- 验证清单

**适合**: 所有人快速了解项目

---

#### [SETUP.md](SETUP.md)
**内容**: 逐步配置指南
- 第 1 步：创建 Xcode 项目
- 第 2 步：配置项目设置
- 第 3 步：添加 Swift 文件
- 第 4 步：配置 Info.plist
- 第 5 步：编译和测试
- 第 6 步：验证功能
- 常见问题排查

**适合**: 开发者配置环境

---

#### [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md)
**内容**: 实现总结和技术细节
- 文件清单和代码统计
- 核心功能实现说明
- 打印逻辑验证（7 页、6 页示例）
- 技术栈
- UI 组件架构
- 快速开始
- 关键特性
- 代码质量说明
- 测试检查清单
- 开发建议

**适合**: 深入理解项目架构

---

#### [INDEX.md](INDEX.md)
**内容**: 本文档（项目导航）

---

## 🎯 核心算法

### 双面打印分页算法

```
输入: PDF 文件
│
├─ 计算页数
│  ├─ oddCount = (totalPages + 1) / 2
│  └─ evenCount = totalPages / 2
│
├─ 第一轮: 奇数页（正序）
│  └─ 提取页面: 0, 2, 4, ... (1st, 3rd, 5th, ...)
│     输出: oddPages.pdf
│
├─ [用户翻纸]
│
└─ 第二轮: 偶数页（逆序 + 补白）
   ├─ 提取页面: 1, 3, 5, ... (2nd, 4th, 6th, ...)
   ├─ 如果 oddCount > evenCount:
   │  └─ 在列表前加 1 页空白页
   ├─ 逆序排列
   └─ 输出: evenPages.pdf
```

### 关键决策树

```
PDF 页数?
├─ 奇数 (如 7 页)
│  ├─ 奇数页 4 张 (1,3,5,7)
│  └─ 偶数页 4 张 (空白,2,4,6) ← 需补白
│
└─ 偶数 (如 6 页)
   ├─ 奇数页 3 张 (1,3,5)
   └─ 偶数页 3 张 (6,4,2) ← 无需补白
```

---

## 🔧 状态机

```
PrintManager 的 PrintState 状态转移：

┌─────────────────────────────────────────────────────┐
│                    状态机流程                         │
└─────────────────────────────────────────────────────┘

    [idle]
      ↓ (用户选择 PDF)
    [ready(url)]
      ↓ (用户点击开始打印)
    [printingOdd]
      ↓ (第一轮打印完成)
    [waitingFlip] ← 显示翻纸指导，等待用户确认
      ↓ (用户点击继续)
    [printingEven]
      ↓ (第二轮打印完成)
    [done] ← 显示完成提示
      ↓ (用户点击返回 / 重新开始)
    [idle]

特殊情况: 只有 1 页 PDF
    idle → ready → printingOdd → done
    (自动跳过 waitingFlip 和 printingEven)
```

### 状态对应的 UI

| 状态 | UI 显示 | 用户操作 |
|-----|--------|--------|
| `idle` | 文件选择按钮 | 点击选择 PDF |
| `ready(url)` | 文件名、页数、开始按钮 | 点击开始打印 |
| `printingOdd` | 加载动画 "正在打印奇数页..." | （无，自动） |
| `waitingFlip` | 翻纸指导、继续按钮 | 点击"已翻纸，继续打印" |
| `printingEven` | 加载动画 "正在打印偶数页..." | （无，自动） |
| `done` | 完成提示、重新开始按钮 | 点击返回或选择新文件 |

---

## 🎨 UI 层次结构

```
DuplexPrintApp (@main)
  └── ContentView (主 View)
      ├── fileImporter (PDF 选择器)
      └── VStack (主布局)
          ├── Text("双面打印助手") (标题)
          ├── Spacer()
          ├── 状态 UI (5 种)
          │  ├── idleStateView()
          │  │   ├── "选择 PDF 文件" 按钮
          │  │   └── 或
          │  │   ├── 文件信息显示
          │  │   ├── "开始打印" 按钮
          │  │   └── "选择其他文件" 按钮
          │  │
          │  ├── loadingView(message:)
          │  │   ├── ProgressView
          │  │   └── 状态文本
          │  │
          │  ├── waitingFlipView()
          │  │   ├── 手掌图标
          │  │   ├── "请翻转纸张"
          │  │   └── "已翻纸，继续打印" 按钮
          │  │
          │  └── doneView()
          │      ├── 勾号图标
          │      ├── "打印完成"
          │      ├── "打印另一个文件" 按钮
          │      └── "返回" 按钮
          │
          ├── Spacer()
          └── 错误消息显示 (如果有)

每个 View 通过 @EnvironmentObject printManager
接收状态更新，自动响应变化
```

---

## 📊 技术架构

```
App Layer (UI)
│
├─ DuplexPrintApp
│  └─ Environment: PrintManager
│
├─ ContentView
│  └─ Subscribes: @EnvironmentObject PrintManager
│     └─ Observes: @Published state
│        └─ Updates: UI dynamically
│
└─ Supporting Views
   ├─ idleStateView()
   ├─ loadingView()
   ├─ waitingFlipView()
   └─ doneView()

Business Logic Layer
│
└─ PrintManager (ObservableObject)
   ├─ State: @Published PrintState
   ├─ Logic: loadPDF(), startPrinting(), continueAfterFlip()
   └─ Integration: Calls PDFProcessor + UIPrintInteractionController

Processing Layer
│
└─ PDFProcessor (Stateless struct)
   ├─ makeOddPagesPDF()
   ├─ makeEvenPagesPDF()
   └─ createBlankPage()

Foundation Layer
│
├─ PDFKit (PDF 文档处理)
├─ UIKit (打印和图形)
└─ SwiftUI (UI 框架)
```

---

## 🧪 测试场景

### Test Case 1: 正常流程 (7 页)
```
1. 点击"选择 PDF 文件"
2. 选择 7 页 PDF → 显示文件名和 "7 页"
3. 点击"开始打印" → 打印对话框弹出，显示 4 页
4. 取消打印 → 返回应用，显示"请翻转纸张"
5. 点击"已翻纸，继续打印" → 打印对话框弹出，显示 4 页
6. 取消打印 → 返回应用，显示"打印完成"
✓ 验证: 第二轮的页面顺序应为 6, 4, 2, 空白
```

### Test Case 2: 偶数页 (6 页)
```
1. 选择 6 页 PDF
2. 第一轮: 3 页 (1, 3, 5)
3. 翻纸
4. 第二轮: 3 页，无空白，顺序为 6, 4, 2
✓ 验证: 无空白页插入
```

### Test Case 3: 单页
```
1. 选择 1 页 PDF
2. 第一轮: 1 页
3. 自动完成（无需翻纸）
✓ 验证: 无 waitingFlip 状态
```

---

## 🔗 相关文件关系

```
DuplexPrintApp.swift
  │ import SwiftUI
  ├─ 创建 @StateObject PrintManager()
  ├─ 在 environmentObject 中传递
  └─ 处理 onOpenURL 事件

PrintManager.swift
  │ import SwiftUI, PDFKit
  ├─ 定义 PrintState 枚举
  ├─ 实现状态转移逻辑
  ├─ 调用 PDFProcessor
  ├─ 调用 UIPrintInteractionController
  └─ 发布 @Published 属性

PDFProcessor.swift
  │ import PDFKit, UIKit
  ├─ 提取 PDF 页面
  ├─ 计算补白逻辑
  ├─ 创建空白页
  └─ 返回 PDF Data

ContentView.swift
  │ import SwiftUI
  ├─ 接收 @EnvironmentObject PrintManager
  ├─ 根据 state 选择 UI
  ├─ 使用 fileImporter 选择 PDF
  └─ 调用 PrintManager 方法

Info.plist
  └─ 配置 PDF 文件关联
```

---

## 📚 学习路径

### 如果你想...

**快速了解功能**
→ 读 [README.md](README.md) 的"功能特性"和"打印逻辑示例"部分

**在 Xcode 中配置项目**
→ 按 [SETUP.md](SETUP.md) 逐步操作

**理解代码架构**
→ 按顺序阅读：
  1. DuplexPrintApp.swift（入口）
  2. PrintManager.swift（状态机）
  3. PDFProcessor.swift（算法）
  4. ContentView.swift（UI）

**深入了解设计决策**
→ 读 [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) 的"设计原则"和"开发建议"

**添加新功能**
→ 参考 [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) 的"后续增强方向"

---

## ✅ 文件完整性检查

- [x] DuplexPrintApp.swift (15 行) — App 入口
- [x] ContentView.swift (165 行) — UI 界面
- [x] PrintManager.swift (80 行) — 状态管理
- [x] PDFProcessor.swift (55 行) — PDF 处理
- [x] Info.plist — 应用配置
- [x] README.md — 用户和开发者文档
- [x] SETUP.md — 项目配置指南
- [x] IMPLEMENTATION_SUMMARY.md — 实现总结
- [x] INDEX.md — 本导航文档

**总计**: 9 个文件，~1100+ 行代码和文档

---

## 🎯 下一步

1. **立即开始**: 按 [SETUP.md](SETUP.md) 在 Xcode 中配置项目
2. **快速验证**: 编译并在模拟器中运行
3. **功能测试**: 参考 [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) 的测试清单
4. **发布应用**: 完善后提交到 App Store

---

**最后更新**: 2026-02-28
**项目状态**: ✅ Ready for Development
**联系支持**: 参考 README.md 的常见问题部分
