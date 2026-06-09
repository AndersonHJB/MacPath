import Cocoa
import FinderSync

/// Finder Sync 扩展：在 Finder 右键菜单中加入「复制路径」。
///
/// 通过把监控目录设为根目录「/」，让菜单对任意文件 / 文件夹都生效。
final class PathFinderSync: FIFinderSync {

    override init() {
        super.init()
        // 监控整个磁盘，这样右键任何文件 / 文件夹都会出现菜单。
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    // MARK: - 菜单

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        // 仅处理：右键选中的文件 / 文件夹，以及右键文件夹空白处。
        guard menuKind == .contextualMenuForItems || menuKind == .contextualMenuForContainer else {
            return nil
        }

        let menu = NSMenu(title: "")
        let current = SharedConfig.defaultFormat

        // 顶层快捷项：按 App 中设置的默认格式复制。
        let main = NSMenuItem(title: "复制路径", action: #selector(copyDefault(_:)), keyEquivalent: "")
        main.target = self
        main.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: nil)
        menu.addItem(main)

        // 可选子菜单：逐项选择三种格式，当前默认格式打勾。
        if SharedConfig.showSubmenu {
            let submenu = NSMenu(title: "复制路径为")
            for fmt in PathFormat.allCases {
                let item = NSMenuItem(title: fmt.title, action: #selector(copyAs(_:)), keyEquivalent: "")
                item.target = self
                item.representedObject = fmt.rawValue
                item.state = (fmt == current) ? .on : .off
                submenu.addItem(item)
            }
            let container = NSMenuItem(title: "复制路径为", action: nil, keyEquivalent: "")
            container.submenu = submenu
            menu.addItem(container)
        }

        return menu
    }

    // MARK: - 动作

    @objc private func copyDefault(_ sender: AnyObject?) {
        copy(using: SharedConfig.defaultFormat)
    }

    @objc private func copyAs(_ sender: NSMenuItem) {
        let raw = (sender.representedObject as? String) ?? PathFormat.full.rawValue
        copy(using: PathFormat(rawValue: raw) ?? .full)
    }

    private func copy(using format: PathFormat) {
        let urls = targetURLs()
        guard !urls.isEmpty else { return }
        let text = SharedConfig.clipboardString(for: urls, format: format)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    /// 取得本次右键操作的目标：优先选中的多个文件，否则是当前文件夹本身。
    private func targetURLs() -> [URL] {
        if let selected = FIFinderSyncController.default().selectedItemURLs(), !selected.isEmpty {
            return selected
        }
        if let target = FIFinderSyncController.default().targetedURL() {
            return [target]
        }
        return []
    }
}
