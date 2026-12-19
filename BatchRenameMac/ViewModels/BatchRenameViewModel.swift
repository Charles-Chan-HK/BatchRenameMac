import AppKit
import Foundation
import Observation
import UniformTypeIdentifiers

@Observable
@MainActor
final class BatchRenameViewModel {
    var items: [RenameItem] = []
    var selectedIDs: Set<UUID> = []

    var activeTab: RenameTab = .overall {
        didSet { recomputePreviews() }
    }

    var chineseConversion: ChineseConversion = .none {
        didSet { recomputePreviews() }
    }

    var overall: OverallRule = OverallRule() {
        didSet { recomputePreviews() }
    }

    var replace: ReplaceRule = ReplaceRule() {
        didSet { recomputePreviews() }
    }

    var addDelete: AddDeleteRule = AddDeleteRule() {
        didSet { recomputePreviews() }
    }

    var isRuleDeckCollapsed: Bool = false
    var undoHistory: [[RenameUndoPair]] = []
    var summaryAlert: BatchRenameSummary?
    var infoBanner: String?

    var canUndo: Bool {
        !undoHistory.isEmpty
    }

    var fileCount: Int {
        items.filter { !$0.isDirectory }.count
    }

    var folderCount: Int {
        items.filter { $0.isDirectory }.count
    }

    var changedCount: Int {
        items.filter { $0.hasChange }.count
    }

    var collapsedRuleSummary: String {
        var parts: [String] = [activeTab.rawValue]
        switch activeTab {
        case .overall:
            if !overall.pattern.isEmpty { parts.append("規則「\(overall.pattern)」") }
            if overall.padWithZeros { parts.append("補齊 \(overall.digitCount) 位") }
            if overall.useLetterNumbering { parts.append("字母編號") }
            if overall.changeExtension && !overall.newExtension.isEmpty { parts.append(".\(overall.newExtension)") }
            if overall.caseOption != .unchanged { parts.append(overall.caseOption.rawValue) }
        case .replace:
            if !replace.findText.isEmpty {
                let prefix = replace.useRegex ? "Regex " : ""
                parts.append("\(prefix)「\(replace.findText)」→「\(replace.replaceText)」")
            }
        case .addDelete:
            if !addDelete.prefix.isEmpty { parts.append("前綴「\(addDelete.prefix)」") }
            if !addDelete.suffix.isEmpty { parts.append("後綴「\(addDelete.suffix)」") }
            if !addDelete.deleteSubstring.isEmpty { parts.append("刪除「\(addDelete.deleteSubstring)」") }
        }
        if chineseConversion != .none {
            parts.append(chineseConversion.rawValue)
        }
        return parts.joined(separator: " · ")
    }

    // MARK: - File Management

    func openFilePicker() {
        let panel = NSOpenPanel()
        panel.title = "批量文件改名 - 選擇文件"
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        panel.resolvesAliases = true

        if panel.runModal() == .OK {
            addFiles(urls: panel.urls)
        }
    }

    func addFiles(urls: [URL]) {
        let existingPaths = Set(items.map { $0.url.standardizedFileURL.path })
        var addedAny = false
        for url in urls {
            let std = url.standardizedFileURL
            guard !existingPaths.contains(std.path) else { continue }
            guard FileManager.default.fileExists(atPath: std.path) else { continue }
            items.append(RenameItem(url: std))
            addedAny = true
        }
        if addedAny {
            recomputePreviews()
            infoBanner = nil
        }
    }

    func removeSelected() {
        guard !selectedIDs.isEmpty else { return }
        items.removeAll { selectedIDs.contains($0.id) }
        selectedIDs.removeAll()
        recomputePreviews()
    }

    func clearAll() {
        items.removeAll()
        selectedIDs.removeAll()
        infoBanner = nil
    }

    func resetRules() {
        overall = OverallRule()
        replace = ReplaceRule()
        addDelete = AddDeleteRule()
        chineseConversion = .none
        recomputePreviews()
    }

    // MARK: - Reordering

    func moveSelectedToTop() {
        guard !selectedIDs.isEmpty else { return }
        let selected = items.filter { selectedIDs.contains($0.id) }
        let rest = items.filter { !selectedIDs.contains($0.id) }
        items = selected + rest
        recomputePreviews()
    }

    func moveSelectedUp() {
        guard !selectedIDs.isEmpty else { return }
        for i in 1..<items.count {
            if selectedIDs.contains(items[i].id) && !selectedIDs.contains(items[i - 1].id) {
                items.swapAt(i, i - 1)
            }
        }
        recomputePreviews()
    }

    func moveSelectedDown() {
        guard !selectedIDs.isEmpty else { return }
        for i in stride(from: items.count - 2, through: 0, by: -1) {
            if selectedIDs.contains(items[i].id) && !selectedIDs.contains(items[i + 1].id) {
                items.swapAt(i, i + 1)
            }
        }
        recomputePreviews()
    }

    func moveSelectedToBottom() {
        guard !selectedIDs.isEmpty else { return }
        let selected = items.filter { selectedIDs.contains($0.id) }
        let rest = items.filter { !selectedIDs.contains($0.id) }
        items = rest + selected
        recomputePreviews()
    }

    // MARK: - Live Preview

    func recomputePreviews() {
        let previews = RenameEngine.computePreviews(
            items: items,
            activeTab: activeTab,
            overall: overall,
            replace: replace,
            addDelete: addDelete,
            chineseConversion: chineseConversion
        )
        for i in items.indices {
            items[i].previewName = previews[i]
            if case .pending = items[i].status {
                // keep pending
            } else {
                items[i].status = .pending
            }
        }
    }

    // MARK: - Execution & Undo

    func executeRename() {
        guard !items.isEmpty else { return }

        let output = RenameEngine.executeBatchRename(
            items: items,
            activeTab: activeTab,
            overall: overall,
            replace: replace,
            addDelete: addDelete,
            chineseConversion: chineseConversion,
            conflictHandler: { [weak self] conflictingName in
                self?.promptConflictResolution(for: conflictingName) ?? .skip
            }
        )

        items = output.updatedItems
        if !output.undoPairs.isEmpty {
            undoHistory.append(output.undoPairs)
        }
        summaryAlert = output.summary
        infoBanner = nil
    }

    func undoLastRename() {
        guard let lastBatch = undoHistory.popLast() else { return }
        let result = RenameEngine.undoBatchRename(pairs: lastBatch, items: items)
        items = result.updatedItems
        recomputePreviews()
        if result.failedCount == 0 {
            infoBanner = "已撤銷上次重命名（恢復 \(result.restoredCount) 個項目）"
        } else {
            infoBanner = "撤銷完成：恢復 \(result.restoredCount) 個，失敗 \(result.failedCount) 個"
        }
    }

    private func promptConflictResolution(for filename: String) -> RenameConflictResolution {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "命名衝突"
        alert.informativeText = "文件名「\(filename)」已經存在，\n是否自動解決當前的命名衝突？\n如果終止批量操作，請按「取消」。"
        alert.addButton(withTitle: "自動重命名")
        alert.addButton(withTitle: "跳過此文件")
        alert.addButton(withTitle: "取消批量操作")

        let response = alert.runModal()
        switch response {
        case .alertFirstButtonReturn:
            return .autoResolve
        case .alertSecondButtonReturn:
            return .skip
        default:
            return .cancel
        }
    }
}
