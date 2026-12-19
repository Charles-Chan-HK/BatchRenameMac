import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @Bindable var viewModel: BatchRenameViewModel
    @State private var isDropTargeted = false

    var body: some View {
        VStack(spacing: 0) {
            // Row 2 Action Bar (exactly matching the user's mockup!)
            actionBarSection
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            // Upper Rule Deck Card (vertical full-width sections, collapsible)
            ruleDeckSection
                .fixedSize(horizontal: false, vertical: true)

            // Lower 100% Full-Width File Preview List
            fileListSection
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(nsColor: .underPageBackgroundColor))
        .navigationTitle("批量文件改名")
        .navigationSubtitle(
            viewModel.items.isEmpty
                ? "0 個項目 · 0 個將更改"
                : "\(viewModel.items.count) 個項目 · \(viewModel.changedCount) 個將更改"
        )
        .toolbar {
            // Right side of Titlebar: Draggable Pill Mode Switcher (整體 | 替換 | 添加/刪除)
            ToolbarItem(placement: .primaryAction) {
                DraggableSegmentedPill(
                    options: RenameTab.allCases,
                    selection: $viewModel.activeTab,
                    label: { $0.rawValue },
                    font: .callout,
                    segmentWidth: 84,
                    verticalPadding: 5
                )
            }
        }
        .alert(item: $viewModel.summaryAlert) { summary in
            Alert(
                title: Text("批量文件改名完成"),
                message: Text(summary.formattedMessage),
                dismissButton: .default(Text("確定"))
            )
        }
    }

    // MARK: - Action Capsule Bar (Row 2)

    private var actionBarSection: some View {
        HStack(spacing: 10) {
            // Capsule 1: ＋ 添加 | − 移除 | 清空
            HStack(spacing: 0) {
                Button {
                    viewModel.openFilePicker()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text("添加")
                    }
                    .font(.callout.weight(.medium))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .help("添加文件或文件夾 (⌘O)")

                Divider().frame(height: 16)

                Button {
                    viewModel.removeSelected()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "minus")
                        Text("移除")
                    }
                    .font(.callout)
                    .foregroundStyle(viewModel.selectedIDs.isEmpty ? Color.secondary.opacity(0.5) : Color.primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.selectedIDs.isEmpty)
                .help("移除所選項目")

                Divider().frame(height: 16)

                Button {
                    viewModel.clearAll()
                } label: {
                    Text("清空")
                        .font(.callout)
                        .foregroundStyle(viewModel.items.isEmpty ? Color.secondary.opacity(0.5) : Color.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.items.isEmpty)
                .help("清空整個列表")
            }
            .background(Capsule().fill(Color(nsColor: .textBackgroundColor)))
            .overlay(Capsule().strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1))

            // Capsule 2: ↶ 撤銷
            Button {
                viewModel.undoLastRename()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.uturn.backward")
                    Text("撤銷")
                }
                .font(.callout.weight(.medium))
                .foregroundStyle(viewModel.canUndo ? Color.primary : Color.secondary.opacity(0.5))
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Capsule().fill(Color(nsColor: .textBackgroundColor)))
                .overlay(Capsule().strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.canUndo)
            .help("撤銷上次重命名 (⌘Z)")

            // Primary Blue CTA Pill: 開始重命名 ⌘R
            Button {
                viewModel.executeRename()
            } label: {
                HStack(spacing: 6) {
                    Text("開始重命名")
                        .fontWeight(.semibold)
                    Text("⌘R")
                        .font(.caption.monospaced())
                        .opacity(0.85)
                }
                .font(.callout)
                .foregroundStyle(Color.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .background(
                    Capsule().fill(
                        viewModel.items.isEmpty
                            ? Color.accentColor.opacity(0.45)
                            : Color.accentColor
                    )
                )
            }
            .buttonStyle(.plain)
            .disabled(viewModel.items.isEmpty)
            .help("執行批量重命名 (⌘R)")

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    // MARK: - Upper Rule Deck Card

    private var ruleDeckSection: some View {
        VStack(spacing: 0) {
            if viewModel.isRuleDeckCollapsed {
                HStack(spacing: 10) {
                    Text("目前規則：")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.accentColor)
                    Text(viewModel.collapsedRuleSummary)
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    Spacer()
                    Button {
                        withAnimation(.snappy(duration: 0.2)) {
                            viewModel.isRuleDeckCollapsed = false
                        }
                    } label: {
                        Text("展開設定 ▾")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color(nsColor: .textBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
                )
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 6)
            } else {
                VStack(spacing: 12) {
                    switch viewModel.activeTab {
                    case .overall:
                        OverallTabView(rule: $viewModel.overall)
                    case .replace:
                        ReplaceTabView(rule: $viewModel.replace)
                    case .addDelete:
                        AddDeleteTabView(rule: $viewModel.addDelete)
                    }

                    Divider()

                    // Shared Footer: 繁簡轉換（全模式通用）+ 重置規則 + ▴ 收起
                    HStack(spacing: 12) {
                        HStack(spacing: 10) {
                            Text("繁簡轉換（全模式通用）")
                                .font(.callout.weight(.semibold))
                                .fixedSize()

                            DraggableSegmentedPill(
                                options: ChineseConversion.allCases,
                                selection: $viewModel.chineseConversion,
                                label: { $0.rawValue },
                                font: .caption,
                                segmentWidth: 92,
                                verticalPadding: 5
                            )
                        }

                        Spacer()

                        Button("重置規則") {
                            viewModel.resetRules()
                        }
                        .buttonStyle(.plain)
                        .font(.callout.weight(.medium))
                        .foregroundStyle(Color.accentColor)

                        Button {
                            withAnimation(.snappy(duration: 0.2)) {
                                viewModel.isRuleDeckCollapsed = true
                            }
                        } label: {
                            Text("▴ 收起")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color(nsColor: .textBackgroundColor))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1)
                )
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 6)
            }
        }
    }

    // MARK: - Bottom 100% Full-Width File Preview List

    private var fileListSection: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text("文件預覽列表")
                    .font(.subheadline.weight(.semibold))

                Text("\(viewModel.fileCount) 文件，\(viewModel.folderCount) 文件夾")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                if let banner = viewModel.infoBanner {
                    Text(banner)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // Compact Reorder Capsule
                HStack(spacing: 2) {
                    reorderButton(systemImage: "arrow.up.to.line", help: "移至頂部") {
                        viewModel.moveSelectedToTop()
                    }
                    reorderButton(systemImage: "arrow.up", help: "上移") {
                        viewModel.moveSelectedUp()
                    }
                    reorderButton(systemImage: "arrow.down", help: "下移") {
                        viewModel.moveSelectedDown()
                    }
                    reorderButton(systemImage: "arrow.down.to.line", help: "移至底部") {
                        viewModel.moveSelectedToBottom()
                    }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Capsule().fill(Color(nsColor: .textBackgroundColor)))
                .overlay(Capsule().strokeBorder(Color(nsColor: .separatorColor), lineWidth: 1))
                .disabled(viewModel.selectedIDs.isEmpty)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 8)

            ZStack(alignment: .bottomTrailing) {
                Group {
                    if viewModel.items.isEmpty {
                        emptyDropZone
                    } else {
                        Table(viewModel.items, selection: $viewModel.selectedIDs) {
                            TableColumn("原文件名") { item in
                                HStack(spacing: 6) {
                                    Image(systemName: item.isDirectory ? "folder.fill" : "doc")
                                        .foregroundStyle(item.isDirectory ? .blue : .secondary)
                                        .frame(width: 14)
                                    Text(item.originalName)
                                        .font(.system(.body, design: .monospaced))
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                        .help(item.originalName)
                                }
                            }
                            .width(min: 240, ideal: 400)

                            TableColumn("") { item in
                                Image(systemName: "arrow.right")
                                    .font(.caption)
                                    .foregroundStyle(item.hasChange ? Color.accentColor : Color.secondary.opacity(0.4))
                            }
                            .width(24)

                            TableColumn("預覽新名稱") { item in
                                Text(item.previewName)
                                    .font(.system(.body, design: .monospaced))
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                    .foregroundStyle(item.hasChange ? Color.accentColor : Color.secondary)
                                    .fontWeight(item.hasChange ? .semibold : .regular)
                                    .help(item.previewName)
                            }
                            .width(min: 240, ideal: 400)

                            TableColumn("結果") { item in
                                statusView(for: item)
                            }
                            .width(min: 76, ideal: 92, max: 140)
                        }
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            isDropTargeted ? Color.accentColor : Color(nsColor: .separatorColor),
                            lineWidth: isDropTargeted ? 2 : 1
                        )
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .onDrop(of: [UTType.fileURL], isTargeted: $isDropTargeted) { providers in
                    handleDrop(providers: providers)
                }

                if !viewModel.items.isEmpty {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(viewModel.changedCount > 0 ? Color.green : Color.secondary)
                            .frame(width: 7, height: 7)
                        Text("將更改 \(viewModel.changedCount) / \(viewModel.items.count) 個項目")
                            .font(.caption.weight(.medium))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.regularMaterial, in: Capsule())
                    .overlay(Capsule().strokeBorder(Color(nsColor: .separatorColor), lineWidth: 0.8))
                    .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                    .padding(.trailing, 28)
                    .padding(.bottom, 28)
                }
            }
        }
    }

    private var emptyDropZone: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray.and.arrow.down")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)

            Text("拖放文件或文件夾到此處")
                .font(.headline)

            Text("或按 ⌘O / 點擊上方「＋ 添加」選擇需要批量改名的項目")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button("選擇文件…") {
                viewModel.openFilePicker()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.regular)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(nsColor: .textBackgroundColor))
    }

    private func reorderButton(systemImage: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.caption)
                .frame(width: 24, height: 20)
        }
        .buttonStyle(.borderless)
        .help(help)
    }

    @ViewBuilder
    private func statusView(for item: RenameItem) -> some View {
        switch item.status {
        case .pending:
            Text(item.hasChange ? "將更改" : "未更改")
                .font(.caption)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(
                    Capsule().fill(
                        item.hasChange
                            ? Color.accentColor.opacity(0.14)
                            : Color.secondary.opacity(0.12)
                    )
                )
                .foregroundStyle(item.hasChange ? Color.accentColor : .secondary)
        case .unchanged:
            Text("未更改")
                .font(.caption)
                .foregroundStyle(.secondary)
        case .success:
            Label("成功", systemImage: "checkmark.circle.fill")
                .font(.caption)
                .foregroundStyle(.green)
        case .failed(let reason):
            Label(reason, systemImage: "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(.red)
                .help(reason)
        }
    }

    // MARK: - Drag & Drop

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        var accepted = false
        for provider in providers where provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            accepted = true
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
                var resolvedURL: URL?
                if let data = item as? Data {
                    resolvedURL = URL(dataRepresentation: data, relativeTo: nil)
                } else if let url = item as? URL {
                    resolvedURL = url
                } else if let str = item as? String {
                    resolvedURL = URL(string: str)
                }
                if let url = resolvedURL {
                    Task { @MainActor in
                        viewModel.addFiles(urls: [url])
                    }
                }
            }
        }
        return accepted
    }
}
