import Foundation

enum RenameStatus: Equatable {
    case pending
    case unchanged
    case success
    case failed(String)

    var displayText: String {
        switch self {
        case .pending:
            return ""
        case .unchanged:
            return "未更改"
        case .success:
            return "成功"
        case .failed(let reason):
            return "失敗：\(reason)"
        }
    }
}

struct RenameItem: Identifiable, Equatable {
    let id: UUID
    var url: URL
    var originalName: String
    var previewName: String
    var status: RenameStatus
    var isDirectory: Bool

    init(url: URL) {
        self.id = UUID()
        self.url = url
        self.originalName = url.lastPathComponent
        self.previewName = url.lastPathComponent
        self.status = .pending
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
        self.isDirectory = isDir.boolValue
    }

    var hasChange: Bool {
        originalName != previewName
    }
}

struct RenameUndoPair: Equatable {
    let itemID: UUID
    let originalURL: URL
    let renamedURL: URL
}

struct BatchRenameSummary: Identifiable {
    let id = UUID()
    let totalCount: Int
    let successCount: Int
    let failedCount: Int
    let unchangedCount: Int

    var formattedMessage: String {
        """
        處理文件：\(totalCount) 個
        ────────────────────
        操作成功：\(successCount) 個
        操作失敗：\(failedCount) 個
        未更改　：\(unchangedCount) 個
        """
    }
}
