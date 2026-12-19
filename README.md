# BatchRenameMac — macOS 批量文件改名工具

一款以 **SwiftUI** 原生打造的 macOS 批量文件與文件夾改名工具（支援 macOS 14.0+，介面配合 macOS 27 UX 設計），完整移植經典 Windows 批量改名功能，並加入 **正則表達式（Regex）**、**全模式繁簡轉換**、**兩階段安全重命名** 與 **一鍵撤銷**。

---

## ✨ 主要功能

### 1. 三大改名模式（支援點擊或拖動膠囊滑動切換）
- **整體（Overall）**
  - 命名規則支援 `*`（原文件名）與 `#`（序號編號），並提供一鍵插入膠囊。
  - 序號支援起始值、增量、位數、不足位補齊（補 `0` 或補字母）及 **字母編號（A–Z / a–z）**。
  - 批量修改擴展名、7 種大小寫轉換選項、自動解決命名衝突（自動加上 `(1)`、`(2)`）。
- **替換（Replace）**
  - 一般字串查找與替換。
  - **正則表達式（Regex）**：支援標準正則語法與 `$1`、`$2` 捕獲群組替換、常用語法快捷膠囊及即時語法錯誤檢查。
  - 支援「區分大小寫」與「同時替換擴展名」。
- **添加 / 刪除（Add / Delete）**
  - 添加前綴、後綴（擴展名之前）及「擴展添加」（指定第 N 個字元位置插入）。
  - 刪除指定子字串及「擴展刪除」（從第 N 個字元開始共刪除 M 個字元）。

### 2. 全模式通用功能
- **繁簡轉換**：內建 macOS `StringTransform`（`簡體 → 繁體` / `繁體 → 簡體`），可單獨使用或與任何模式疊加。
- **即時全寬預覽**：上下配置設計，原文件名與預覽新名稱 100% 全寬顯示，超長檔名一覽無遺；支援一鍵收起規則面板。
- **兩階段安全重命名**：先移至暫存檔名再移至目標名稱，安全處理循環改名（例如 `A_1 → A_2`、`A_2 → A_3`）及 APFS 僅變更大小寫的情況。
- **一鍵撤銷（`⌘Z`）**：完整保留批次重命名紀錄，隨時恢復原檔名。
- **原生日間 / 深色自適應介面**：跟隨系統外觀自動切換純淨白色／暗黑背景。

---

## ⌨️ 快捷鍵

| 快捷鍵 | 功能 |
| :--- | :--- |
| `⌘O` | 添加文件或文件夾（亦支援直接拖放至視窗） |
| `⌘R` | 開始執行批量重命名 |
| `⌘Z` | 撤銷上次重命名 |
| `Delete` | 從列表移除所選項目 |
| `⌥⌘T` | 收起 / 展開上方規則面板 |

---

## 🛠 建置與執行

### 環境需求
- macOS 14.0 (Sonoma) 或以上
- Xcode 16 / 27 或以上

### 使用 Xcode 開啟
1. 開啟 `BatchRenameMac.xcodeproj`。
2. 選擇 `BatchRenameMac` Scheme 與 `My Mac` 目標。
3. 按下 `⌘R` 即可編譯並執行。

### 使用終端機建置 Release 版本
```bash
xcodebuild \
  -project BatchRenameMac.xcodeproj \
  -scheme BatchRenameMac \
  -configuration Release \
  -derivedDataPath build \
  build
```
編譯完成的應用程式位於：
`build/Build/Products/Release/BatchRenameMac.app`

---

## 📁 專案結構

```text
BatchRenameMac/
├── BatchRenameMac.xcodeproj/
├── BatchRenameMac/
│   ├── BatchRenameMacApp.swift        # 應用程式入口與選單快捷鍵
│   ├── Models/
│   │   ├── RenameItem.swift           # 文件項目、狀態與撤銷紀錄模型
│   │   └── RenameSettings.swift       # 改名規則與繁簡轉換設定模型
│   ├── Engine/
│   │   └── RenameEngine.swift         # 改名引擎、Regex、繁簡轉換、兩階段重命名與撤銷
│   ├── ViewModels/
│   │   └── BatchRenameViewModel.swift # 狀態管理、排序與即時預覽
│   ├── Views/
│   │   ├── ContentView.swift          # 主視窗（上下全寬配置）
│   │   ├── OverallTabView.swift       # 整體改名規則介面
│   │   ├── ReplaceTabView.swift       # 替換與 Regex 介面
│   │   ├── AddDeleteTabView.swift     # 添加/刪除規則介面
│   │   └── DraggableSegmentedPill.swift # 可拖動滑動切換膠囊元件
│   └── Resources/
│       └── Assets.xcassets/           # AppIcon 與 AccentColor
├── .gitignore
└── README.md
```
