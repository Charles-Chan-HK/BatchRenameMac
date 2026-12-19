import Foundation

enum RenameTab: String, CaseIterable, Identifiable {
    case overall = "整體"
    case replace = "替換"
    case addDelete = "添加/刪除"

    var id: String { rawValue }
}

enum LetterCase: String, CaseIterable, Identifiable {
    case uppercase = "大寫"
    case lowercase = "小寫"

    var id: String { rawValue }
}

enum CaseOption: String, CaseIterable, Identifiable {
    case unchanged = "不改變"
    case nameLowercase = "改變文件名為小寫"
    case extLowercase = "改變擴展名為小寫"
    case bothLowercase = "改變文件名和擴展名為小寫"
    case nameUppercase = "改變文件名為大寫"
    case extUppercase = "改變擴展名為大寫"
    case bothUppercase = "改變文件名和擴展名為大寫"

    var id: String { rawValue }
}

enum ChineseConversion: String, CaseIterable, Identifiable {
    case none = "不轉換"
    case simplifiedToTraditional = "簡體 → 繁體"
    case traditionalToSimplified = "繁體 → 簡體"

    var id: String { rawValue }
}

struct OverallRule: Equatable {
    /// Naming pattern: `*` = original base name, `#` = sequence number/letter.
    /// Empty pattern keeps original base name.
    var pattern: String = ""
    var startValue: Int = 1
    var increment: Int = 1
    var digitCount: Int = 1
    var padWithZeros: Bool = false
    var useLetterNumbering: Bool = false
    var letterCase: LetterCase = .uppercase
    var changeExtension: Bool = false
    var newExtension: String = ""
    var caseOption: CaseOption = .unchanged
    var autoResolveConflict: Bool = true
}

struct ReplaceRule: Equatable {
    var findText: String = ""
    var replaceText: String = ""
    var useRegex: Bool = false
    var caseSensitive: Bool = false
    var includeExtension: Bool = false
}

struct AddDeleteRule: Equatable {
    /// Prefix added before filename
    var prefix: String = ""
    /// Suffix added after base filename (before extension)
    var suffix: String = ""
    /// Extended insert at 1-based character position
    var enableInsertAtPosition: Bool = false
    var insertPosition: Int = 1
    var insertText: String = ""
    /// Delete all occurrences of this substring from base filename
    var deleteSubstring: String = ""
    /// Extended delete starting at 1-based character position for N characters
    var enableDeleteAtPosition: Bool = false
    var deleteStartPosition: Int = 1
    var deleteCount: Int = 1
}
