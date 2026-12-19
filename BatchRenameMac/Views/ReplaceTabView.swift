import SwiftUI

struct ReplaceTabView: View {
    @Binding var rule: ReplaceRule

    private var regexError: String? {
        guard rule.useRegex else { return nil }
        return RenameEngine.validateRegex(rule.findText)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(rule.useRegex ? "正則表達式（Regex）" : "把（查找舊字符）")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        if rule.useRegex {
                            HStack(spacing: 4) {
                                regexChip(#"\d+"#, help: "連續數字")
                                regexChip(#"\s+"#, help: "空白字元")
                                regexChip("(.*)", help: "捕獲群組")
                            }
                        }
                    }

                    TextField(
                        rule.useRegex ? #"例如：(\d{4})-(\d{2})-(\d{2})"# : "輸入需要替換的舊字符",
                        text: $rule.findText
                    )
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color(nsColor: .textBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(
                                regexError != nil ? Color.red : Color(nsColor: .separatorColor),
                                lineWidth: regexError != nil ? 1.5 : 1
                            )
                    )

                    if let err = regexError {
                        Label("正則語法錯誤：\(err)", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.red)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(rule.useRegex ? "替換模板（支援 $1、$2…）" : "替換成（新字符，留空即刪除）")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        if rule.useRegex {
                            HStack(spacing: 4) {
                                replaceChip("$1", help: "第 1 組捕獲")
                                replaceChip("$2", help: "第 2 組捕獲")
                            }
                        }
                    }

                    TextField(
                        rule.useRegex ? "例如：$1_$2_$3（留空即刪除）" : "輸入新字符",
                        text: $rule.replaceText
                    )
                    .textFieldStyle(.plain)
                    .font(.system(.body, design: .monospaced))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color(nsColor: .textBackgroundColor))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
                    )
                }
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 18) {
                Toggle("使用正則表達式 (Regex)", isOn: $rule.useRegex)
                    .toggleStyle(.checkbox)
                Toggle("區分大小寫", isOn: $rule.caseSensitive)
                    .toggleStyle(.checkbox)
                Toggle("同時替換擴展名", isOn: $rule.includeExtension)
                    .toggleStyle(.checkbox)
            }
            .font(.callout)
        }
    }

    private func regexChip(_ token: String, help: String) -> some View {
        Button {
            rule.findText.append(token)
        } label: {
            Text(token)
                .font(.caption.monospaced().weight(.medium))
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(Color.accentColor.opacity(0.14), in: Capsule())
                .foregroundStyle(Color.accentColor)
        }
        .buttonStyle(.plain)
        .help("插入 \(token)（\(help)）")
    }

    private func replaceChip(_ token: String, help: String) -> some View {
        Button {
            rule.replaceText.append(token)
        } label: {
            Text(token)
                .font(.caption.monospaced().weight(.medium))
                .padding(.horizontal, 7)
                .padding(.vertical, 2)
                .background(Color.accentColor.opacity(0.14), in: Capsule())
                .foregroundStyle(Color.accentColor)
        }
        .buttonStyle(.plain)
        .help("插入 \(token)（\(help)）")
    }
}
