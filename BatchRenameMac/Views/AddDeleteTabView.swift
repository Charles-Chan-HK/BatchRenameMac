import SwiftUI

struct AddDeleteTabView: View {
    @Binding var rule: AddDeleteRule

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // 添加字符
            VStack(alignment: .leading, spacing: 8) {
                Text("添加字符")
                    .font(.subheadline.weight(.semibold))

                HStack(spacing: 12) {
                    TextField("文件名前添加（前綴）", text: $rule.prefix)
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

                    TextField("文件名後添加（後綴）", text: $rule.suffix)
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

                HStack(spacing: 6) {
                    Toggle("擴展添加：從第", isOn: $rule.enableInsertAtPosition)
                        .toggleStyle(.checkbox)
                        .fixedSize()

                    TextField("", value: $rule.insertPosition, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 50)
                        .disabled(!rule.enableInsertAtPosition)

                    Stepper("", value: $rule.insertPosition, in: 1...255)
                        .labelsHidden()
                        .controlSize(.small)
                        .disabled(!rule.enableInsertAtPosition)

                    Text("個字符開始，插入")
                        .foregroundStyle(rule.enableInsertAtPosition ? .primary : .secondary)
                        .fixedSize()

                    TextField("要插入的字串", text: $rule.insertText)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(.body, design: .monospaced))
                        .frame(maxWidth: 200)
                        .disabled(!rule.enableInsertAtPosition)
                }
                .font(.callout)
            }

            // 刪除字符
            VStack(alignment: .leading, spacing: 8) {
                Text("刪除字符")
                    .font(.subheadline.weight(.semibold))

                TextField("刪除文件名中的指定字串（例如：_副本）", text: $rule.deleteSubstring)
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

                HStack(spacing: 6) {
                    Toggle("擴展刪除：從第", isOn: $rule.enableDeleteAtPosition)
                        .toggleStyle(.checkbox)
                        .fixedSize()

                    TextField("", value: $rule.deleteStartPosition, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 50)
                        .disabled(!rule.enableDeleteAtPosition)

                    Stepper("", value: $rule.deleteStartPosition, in: 1...255)
                        .labelsHidden()
                        .controlSize(.small)
                        .disabled(!rule.enableDeleteAtPosition)

                    Text("個字符開始，共刪除")
                        .foregroundStyle(rule.enableDeleteAtPosition ? .primary : .secondary)
                        .fixedSize()

                    TextField("", value: $rule.deleteCount, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 50)
                        .disabled(!rule.enableDeleteAtPosition)

                    Stepper("", value: $rule.deleteCount, in: 1...255)
                        .labelsHidden()
                        .controlSize(.small)
                        .disabled(!rule.enableDeleteAtPosition)

                    Text("個字符")
                        .foregroundStyle(rule.enableDeleteAtPosition ? .primary : .secondary)
                        .fixedSize()
                }
                .font(.callout)
            }
        }
    }
}
