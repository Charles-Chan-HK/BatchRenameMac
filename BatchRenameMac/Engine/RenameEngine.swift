import Foundation

enum RenameConflictResolution {
    case autoResolve
    case skip
    case cancel
}

struct RenameEngine {

    // MARK: - Filename Splitting & Joining

    /// Splits a filename into `(baseName, ext)` where `ext` does NOT include the leading dot.
    /// Directories do not split extensions; dotfiles like `.gitignore` keep their whole name as `baseName`.
    static func splitFilename(_ filename: String, isDirectory: Bool) -> (base: String, ext: String) {
        if isDirectory {
            return (filename, "")
        }
        guard let dotIndex = filename.lastIndex(of: "."), dotIndex != filename.startIndex else {
            return (filename, "")
        }
        let base = String(filename[..<dotIndex])
        let ext = String(filename[filename.index(after: dotIndex)...])
        return (base, ext)
    }

    static func joinFilename(base: String, ext: String) -> String {
        if ext.isEmpty {
            return base
        }
        return "\(base).\(ext)"
    }

    // MARK: - Traditional / Simplified Chinese Conversion

    static func convertChinese(_ text: String, mode: ChineseConversion) -> String {
        switch mode {
        case .none:
            return text
        case .simplifiedToTraditional:
            return text.applyingTransform(StringTransform("Simplified-Traditional"), reverse: false) ?? text
        case .traditionalToSimplified:
            return text.applyingTransform(StringTransform("Traditional-Simplified"), reverse: false) ?? text
        }
    }

    // MARK: - Validation

    static func validateRegex(_ pattern: String) -> String? {
        guard !pattern.isEmpty else { return nil }
        do {
            _ = try NSRegularExpression(pattern: pattern, options: [])
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    static func validateFilename(_ name: String) -> String? {
        if name.isEmpty {
            return "文件名不能為空"
        }
        if name == "." || name == ".." {
            return "無效的文件名"
        }
        if name.contains("/") || name.contains(":") || name.contains("\0") {
            return "文件名不能包含 / 或 : 字符"
        }
        return nil
    }

    // MARK: - Sequence Formatting

    /// Converts a positive 1-based integer to bijective base-26 letters (1->A, 26->Z, 27->AA).
    static func formatSequenceToken(
        value: Int,
        digitCount: Int,
        pad: Bool,
        useLetters: Bool,
        letterCase: LetterCase
    ) -> String {
        let clampedDigits = max(1, min(digitCount, 12))
        if useLetters {
            var n = max(1, value)
            var chars: [Character] = []
            let baseScalar: UInt32 = (letterCase == .uppercase) ? 65 : 97
            while n > 0 {
                n -= 1
                let rem = UInt32(n % 26)
                if let scalar = UnicodeScalar(baseScalar + rem) {
                    chars.append(Character(scalar))
                }
                n /= 26
            }
            var result = String(chars.reversed())
            if pad && result.count < clampedDigits {
                let padChar: Character = (letterCase == .uppercase) ? "A" : "a"
                result = String(repeating: padChar, count: clampedDigits - result.count) + result
            }
            return result
        } else {
            let isNegative = value < 0
            var numStr = String(abs(value))
            if pad && numStr.count < clampedDigits {
                numStr = String(repeating: "0", count: clampedDigits - numStr.count) + numStr
            }
            return isNegative ? "-\(numStr)" : numStr
        }
    }

    // MARK: - Single Item Transformation

    static func computeTargetName(
        originalName: String,
        isDirectory: Bool,
        index: Int,
        activeTab: RenameTab,
        overall: OverallRule,
        replace: ReplaceRule,
        addDelete: AddDeleteRule,
        chineseConversion: ChineseConversion = .none
    ) -> String {
        var (base, ext) = splitFilename(originalName, isDirectory: isDirectory)

        switch activeTab {
        case .overall:
            if !overall.pattern.isEmpty {
                let seqValue = overall.startValue + index * overall.increment
                let seqToken = formatSequenceToken(
                    value: seqValue,
                    digitCount: overall.digitCount,
                    pad: overall.padWithZeros,
                    useLetters: overall.useLetterNumbering,
                    letterCase: overall.letterCase
                )
                var built = ""
                for ch in overall.pattern {
                    if ch == "*" {
                        built.append(base)
                    } else if ch == "#" {
                        built.append(seqToken)
                    } else {
                        built.append(ch)
                    }
                }
                base = built
            }

            if overall.changeExtension && !isDirectory {
                let cleanedExt = overall.newExtension
                    .trimmingCharacters(in: .whitespaces)
                    .drop(while: { $0 == "." })
                ext = String(cleanedExt)
            }

            switch overall.caseOption {
            case .unchanged:
                break
            case .nameLowercase:
                base = base.lowercased()
            case .extLowercase:
                ext = ext.lowercased()
            case .bothLowercase:
                base = base.lowercased()
                ext = ext.lowercased()
            case .nameUppercase:
                base = base.uppercased()
            case .extUppercase:
                ext = ext.uppercased()
            case .bothUppercase:
                base = base.uppercased()
                ext = ext.uppercased()
            }

        case .replace:
            if !replace.findText.isEmpty {
                if replace.useRegex {
                    let regexOptions: NSRegularExpression.Options = replace.caseSensitive ? [] : [.caseInsensitive]
                    if let regex = try? NSRegularExpression(pattern: replace.findText, options: regexOptions) {
                        if replace.includeExtension || isDirectory {
                            let range = NSRange(originalName.startIndex..., in: originalName)
                            let replaced = regex.stringByReplacingMatches(
                                in: originalName,
                                options: [],
                                range: range,
                                withTemplate: replace.replaceText
                            )
                            (base, ext) = splitFilename(replaced, isDirectory: isDirectory)
                        } else {
                            let range = NSRange(base.startIndex..., in: base)
                            base = regex.stringByReplacingMatches(
                                in: base,
                                options: [],
                                range: range,
                                withTemplate: replace.replaceText
                            )
                        }
                    }
                } else {
                    let options: String.CompareOptions = replace.caseSensitive ? [] : [.caseInsensitive]
                    if replace.includeExtension || isDirectory {
                        let replaced = originalName.replacingOccurrences(of: replace.findText, with: replace.replaceText, options: options)
                        (base, ext) = splitFilename(replaced, isDirectory: isDirectory)
                    } else {
                        base = base.replacingOccurrences(of: replace.findText, with: replace.replaceText, options: options)
                    }
                }
            }

        case .addDelete:
            if !addDelete.deleteSubstring.isEmpty {
                base = base.replacingOccurrences(of: addDelete.deleteSubstring, with: "")
            }

            if addDelete.enableDeleteAtPosition && addDelete.deleteCount > 0 {
                let chars = Array(base)
                let startIdx = max(0, addDelete.deleteStartPosition - 1)
                if startIdx < chars.count {
                    let endIdx = min(chars.count, startIdx + addDelete.deleteCount)
                    var mutable = chars
                    mutable.removeSubrange(startIdx..<endIdx)
                    base = String(mutable)
                }
            }

            if addDelete.enableInsertAtPosition && !addDelete.insertText.isEmpty {
                var chars = Array(base)
                let insertIdx = max(0, min(chars.count, addDelete.insertPosition - 1))
                chars.insert(contentsOf: addDelete.insertText, at: insertIdx)
                base = String(chars)
            }

            base = addDelete.prefix + base + addDelete.suffix
        }

        // Apply Traditional / Simplified Chinese conversion across all modes (to base name)
        if chineseConversion != .none {
            base = convertChinese(base, mode: chineseConversion)
        }

        return joinFilename(base: base, ext: ext)
    }

    // MARK: - Batch Preview Computation

    static func computePreviews(
        items: [RenameItem],
        activeTab: RenameTab,
        overall: OverallRule,
        replace: ReplaceRule,
        addDelete: AddDeleteRule,
        chineseConversion: ChineseConversion = .none
    ) -> [String] {
        var results: [String] = []
        results.reserveCapacity(items.count)

        let autoResolve = (activeTab == .overall) ? overall.autoResolveConflict : true
        var usedPerDirectory: [String: Set<String>] = [:]

        for (index, item) in items.enumerated() {
            var candidate = computeTargetName(
                originalName: item.originalName,
                isDirectory: item.isDirectory,
                index: index,
                activeTab: activeTab,
                overall: overall,
                replace: replace,
                addDelete: addDelete,
                chineseConversion: chineseConversion
            )
            let dirKey = item.url.deletingLastPathComponent().path
            var used = usedPerDirectory[dirKey, default: []]

            if autoResolve && used.contains(candidate.lowercased()) {
                candidate = resolveUniqueName(
                    candidate: candidate,
                    isDirectory: item.isDirectory,
                    isOccupied: { name in used.contains(name.lowercased()) }
                )
            }
            used.insert(candidate.lowercased())
            usedPerDirectory[dirKey] = used
            results.append(candidate)
        }

        return results
    }

    static func resolveUniqueName(
        candidate: String,
        isDirectory: Bool,
        isOccupied: (String) -> Bool
    ) -> String {
        let (base, ext) = splitFilename(candidate, isDirectory: isDirectory)
        var counter = 1
        while true {
            let attempt = joinFilename(base: "\(base)(\(counter))", ext: ext)
            if !isOccupied(attempt) {
                return attempt
            }
            counter += 1
        }
    }

    // MARK: - Safe Two-Phase Execution on Disk

    struct ExecutionOutput {
        var updatedItems: [RenameItem]
        var undoPairs: [RenameUndoPair]
        var summary: BatchRenameSummary
    }

    static func executeBatchRename(
        items: [RenameItem],
        activeTab: RenameTab,
        overall: OverallRule,
        replace: ReplaceRule,
        addDelete: AddDeleteRule,
        chineseConversion: ChineseConversion = .none,
        conflictHandler: (String) -> RenameConflictResolution = { _ in .autoResolve }
    ) -> ExecutionOutput {
        let fm = FileManager.default
        var updatedItems = items
        var undoPairs: [RenameUndoPair] = []
        var successCount = 0
        var failedCount = 0
        var unchangedCount = 0

        let autoResolve = (activeTab == .overall) ? overall.autoResolveConflict : false

        struct PlannedOp {
            let index: Int
            let sourceURL: URL
            var targetURL: URL
            let isDirectory: Bool
        }

        var plannedOps: [PlannedOp] = []
        var sourceSetLower: Set<String> = []

        for (index, item) in items.enumerated() {
            let rawTarget = computeTargetName(
                originalName: item.originalName,
                isDirectory: item.isDirectory,
                index: index,
                activeTab: activeTab,
                overall: overall,
                replace: replace,
                addDelete: addDelete,
                chineseConversion: chineseConversion
            )

            if let err = validateFilename(rawTarget) {
                updatedItems[index].status = .failed(err)
                failedCount += 1
                continue
            }

            if rawTarget == item.originalName {
                updatedItems[index].status = .unchanged
                unchangedCount += 1
                continue
            }

            let targetURL = item.url.deletingLastPathComponent().appendingPathComponent(rawTarget)
            plannedOps.append(PlannedOp(index: index, sourceURL: item.url, targetURL: targetURL, isDirectory: item.isDirectory))
            sourceSetLower.insert(item.url.path.lowercased())
        }

        var reservedTargetsLower: Set<String> = []
        var resolvedOps: [PlannedOp] = []
        var aborted = false

        for var op in plannedOps {
            if aborted {
                updatedItems[op.index].status = .unchanged
                unchangedCount += 1
                continue
            }

            let dirURL = op.sourceURL.deletingLastPathComponent()
            let isOccupied: (String) -> Bool = { candidateName in
                let candidateURL = dirURL.appendingPathComponent(candidateName)
                let key = candidateURL.path.lowercased()
                if reservedTargetsLower.contains(key) {
                    return true
                }
                if fm.fileExists(atPath: candidateURL.path) {
                    if candidateURL.path.lowercased() == op.sourceURL.path.lowercased() {
                        return false
                    }
                    if sourceSetLower.contains(key) {
                        return false
                    }
                    return true
                }
                return false
            }

            let initialName = op.targetURL.lastPathComponent
            if isOccupied(initialName) {
                let decision: RenameConflictResolution = autoResolve ? .autoResolve : conflictHandler(initialName)
                switch decision {
                case .autoResolve:
                    let uniqueName = resolveUniqueName(
                        candidate: initialName,
                        isDirectory: op.isDirectory,
                        isOccupied: isOccupied
                    )
                    op.targetURL = dirURL.appendingPathComponent(uniqueName)
                case .skip:
                    updatedItems[op.index].status = .failed("目標文件名已存在")
                    failedCount += 1
                    continue
                case .cancel:
                    aborted = true
                    updatedItems[op.index].status = .unchanged
                    unchangedCount += 1
                    continue
                }
            }

            reservedTargetsLower.insert(op.targetURL.path.lowercased())
            resolvedOps.append(op)
        }

        struct StagedOp {
            let op: PlannedOp
            let tempURL: URL
        }
        var staged: [StagedOp] = []

        for op in resolvedOps {
            let dirURL = op.sourceURL.deletingLastPathComponent()
            let tempName = ".batchrename_tmp_\(UUID().uuidString)"
            let tempURL = dirURL.appendingPathComponent(tempName)
            do {
                try fm.moveItem(at: op.sourceURL, to: tempURL)
                staged.append(StagedOp(op: op, tempURL: tempURL))
            } catch {
                updatedItems[op.index].status = .failed(error.localizedDescription)
                failedCount += 1
            }
        }

        for item in staged {
            do {
                try fm.moveItem(at: item.tempURL, to: item.op.targetURL)
                let idx = item.op.index
                updatedItems[idx].url = item.op.targetURL
                updatedItems[idx].originalName = item.op.targetURL.lastPathComponent
                updatedItems[idx].previewName = item.op.targetURL.lastPathComponent
                updatedItems[idx].status = .success
                undoPairs.append(
                    RenameUndoPair(
                        itemID: updatedItems[idx].id,
                        originalURL: item.op.sourceURL,
                        renamedURL: item.op.targetURL
                    )
                )
                successCount += 1
            } catch {
                try? fm.moveItem(at: item.tempURL, to: item.op.sourceURL)
                updatedItems[item.op.index].status = .failed(error.localizedDescription)
                failedCount += 1
            }
        }

        let summary = BatchRenameSummary(
            totalCount: items.count,
            successCount: successCount,
            failedCount: failedCount,
            unchangedCount: unchangedCount
        )

        return ExecutionOutput(updatedItems: updatedItems, undoPairs: undoPairs, summary: summary)
    }

    // MARK: - Safe Two-Phase Undo

    static func undoBatchRename(
        pairs: [RenameUndoPair],
        items: [RenameItem]
    ) -> (updatedItems: [RenameItem], restoredCount: Int, failedCount: Int) {
        let fm = FileManager.default
        var updatedItems = items
        var restored = 0
        var failed = 0

        var staged: [(pair: RenameUndoPair, tempURL: URL)] = []
        for pair in pairs {
            guard fm.fileExists(atPath: pair.renamedURL.path) else {
                failed += 1
                continue
            }
            let tempURL = pair.renamedURL.deletingLastPathComponent()
                .appendingPathComponent(".batchrename_undo_\(UUID().uuidString)")
            do {
                try fm.moveItem(at: pair.renamedURL, to: tempURL)
                staged.append((pair, tempURL))
            } catch {
                failed += 1
            }
        }

        for entry in staged {
            do {
                try fm.moveItem(at: entry.tempURL, to: entry.pair.originalURL)
                if let idx = updatedItems.firstIndex(where: { $0.id == entry.pair.itemID }) {
                    updatedItems[idx].url = entry.pair.originalURL
                    updatedItems[idx].originalName = entry.pair.originalURL.lastPathComponent
                    updatedItems[idx].status = .pending
                }
                restored += 1
            } catch {
                try? fm.moveItem(at: entry.tempURL, to: entry.pair.renamedURL)
                failed += 1
            }
        }

        return (updatedItems, restored, failed)
    }
}
