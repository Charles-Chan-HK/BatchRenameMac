import SwiftUI

struct OverallTabView: View {
    @Binding var rule: OverallRule

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // 1. 命名規則 (Full-width)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Text("命名規則")
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    tokenChip(label: "+ * 原名") {
                        rule.pattern.append("*")
                    }
                    tokenChip(label: "+ # 編號") {
                        rule.pattern.append("#")
                    }
                }

                TextField("留空則保留原名（例如：A_#）", text: $rule.pattern)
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

                Text("使用 * 插入原文件名，# 插入序號")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // 2. 序號設定 (3 equal wide columns)
            VStack(alignment: .leading, spacing: 8) {
                Text("序號設定")
                    .font(.subheadline.weight(.semibold))

                HStack(spacing: 12) {
                    wideNumberField(title: "開始於", value: $rule.startValue, range: 0...999_999)
                    wideNumberField(title: "增量", value: $rule.increment, range: 1...10_000)
                    wideNumberField(title: "位數", value: $rule.digitCount, range: 1...12)
                }

                HStack(spacing: 16) {
                    Toggle("不足位補齊", isOn: $rule.padWithZeros)
                        .toggleStyle(.checkbox)

                    Toggle("字母編號", isOn: $rule.useLetterNumbering)
                        .toggleStyle(.checkbox)

                    if rule.useLetterNumbering {
                        Picker("", selection: $rule.letterCase) {
                            ForEach(LetterCase.allCases) { item in
                                Text(item.rawValue).tag(item)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 72)
                    }
                }
                .font(.callout)
            }

            // 3. 擴展名與選項 (Single clean full-width row)
            VStack(alignment: .leading, spacing: 8) {
                Text("擴展名與選項")
                    .font(.subheadline.weight(.semibold))

                HStack(spacing: 10) {
                    Toggle("擴展名改成", isOn: $rule.changeExtension)
                        .toggleStyle(.checkbox)
                        .fixedSize()

                    TextField("jpg", text: $rule.newExtension)
                        .textFieldStyle(.plain)
                        .font(.system(.body, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .frame(width: 72)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color(nsColor: .textBackgroundColor))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
                        )
                        .disabled(!rule.changeExtension)
                        .opacity(rule.changeExtension ? 1 : 0.6)

                    Picker("", selection: $rule.caseOption) {
                        ForEach(CaseOption.allCases) { option in
                            Text(option == .unchanged ? "大小寫：不改變" : option.rawValue).tag(option)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Toggle("自動解決命名衝突", isOn: $rule.autoResolveConflict)
                    .toggleStyle(.checkbox)
                    .font(.callout)
            }
        }
    }

    private func tokenChip(label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .background(Color.accentColor.opacity(0.14), in: Capsule())
                .foregroundStyle(Color.accentColor)
        }
        .buttonStyle(.plain)
    }

    private func wideNumberField(title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack(spacing: 4) {
                TextField("", value: value, format: .number)
                    .textFieldStyle(.plain)
                    .font(.body.monospacedDigit())
                    .frame(maxWidth: .infinity, alignment: .leading)
                Stepper("", value: value, in: range)
                    .labelsHidden()
                    .controlSize(.small)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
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
}
