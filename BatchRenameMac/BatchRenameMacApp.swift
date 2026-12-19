import SwiftUI

@main
struct BatchRenameMacApp: App {
    @State private var viewModel = BatchRenameViewModel()

    var body: some Scene {
        WindowGroup("批量文件改名") {
            ContentView(viewModel: viewModel)
                .frame(minWidth: 860, minHeight: 680)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("添加文件…") {
                    viewModel.openFilePicker()
                }
                .keyboardShortcut("o", modifiers: .command)
            }
            CommandGroup(replacing: .undoRedo) {
                Button("撤銷上次重命名") {
                    viewModel.undoLastRename()
                }
                .keyboardShortcut("z", modifiers: .command)
                .disabled(!viewModel.canUndo)
            }
            CommandMenu("操作") {
                Button("開始重命名") {
                    viewModel.executeRename()
                }
                .keyboardShortcut("r", modifiers: .command)
                .disabled(viewModel.items.isEmpty)

                Divider()

                Button("移除所選項目") {
                    viewModel.removeSelected()
                }
                .keyboardShortcut(.delete, modifiers: [])
                .disabled(viewModel.selectedIDs.isEmpty)

                Button("清空列表") {
                    viewModel.clearAll()
                }
                .disabled(viewModel.items.isEmpty)

                Divider()

                Button(viewModel.isRuleDeckCollapsed ? "展開規則面板" : "收起規則面板") {
                    withAnimation(.snappy(duration: 0.2)) {
                        viewModel.isRuleDeckCollapsed.toggle()
                    }
                }
                .keyboardShortcut("t", modifiers: [.command, .option])
            }
        }
    }
}
