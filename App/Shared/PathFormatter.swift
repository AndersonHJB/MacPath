import Foundation

/// 复制路径时支持的三种格式。容器 App 与 Finder 扩展共用同一份定义。
enum PathFormat: String, CaseIterable, Identifiable {
    /// 完整 POSIX 路径，例如 /Users/you/Documents/file.txt
    case full
    /// 带引号的完整路径，例如 "/Users/you/My Folder/file.txt"（路径含空格时更安全）
    case quoted
    /// 仅文件名（不含路径），例如 file.txt
    case name

    var id: String { rawValue }

    /// 显示在菜单 / 设置界面中的中文标题。
    var title: String {
        switch self {
        case .full:   return "完整路径"
        case .quoted: return "带引号的路径"
        case .name:   return "仅文件名"
        }
    }

    /// 把单个文件 URL 转成对应格式的字符串。
    func string(for url: URL) -> String {
        switch self {
        case .full:   return url.path
        case .quoted: return "\"\(url.path)\""
        case .name:   return url.lastPathComponent
        }
    }
}

/// 容器 App 与 Finder 扩展之间共享的设置（通过 App Group 存取）。
enum SharedConfig {
    /// App Group 标识符 —— App 与扩展两个 target 的 entitlements 必须一致。
    static let appGroup = "group.com.macpath.app"

    private static let keyDefaultFormat = "defaultFormat"
    private static let keyShowSubmenu = "showSubmenu"

    /// 共享的 UserDefaults。若 App Group 不可用（例如未签名场景）则退回标准域，
    /// 扩展仍可正常工作，只是读不到 App 里改的默认格式。
    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroup) ?? .standard
    }

    /// 右键「复制路径」时使用的默认格式（可在 App 中修改）。
    static var defaultFormat: PathFormat {
        get {
            let raw = defaults.string(forKey: keyDefaultFormat) ?? PathFormat.full.rawValue
            return PathFormat(rawValue: raw) ?? .full
        }
        set { defaults.set(newValue.rawValue, forKey: keyDefaultFormat) }
    }

    /// 是否在右键菜单中额外显示「复制路径为 ▸」子菜单（可逐项选择三种格式）。
    static var showSubmenu: Bool {
        get {
            // 没存过时默认开启。
            if defaults.object(forKey: keyShowSubmenu) == nil { return true }
            return defaults.bool(forKey: keyShowSubmenu)
        }
        set { defaults.set(newValue, forKey: keyShowSubmenu) }
    }

    /// 把多个文件按指定格式拼成可复制到剪贴板的字符串（每个一行）。
    static func clipboardString(for urls: [URL], format: PathFormat) -> String {
        urls.map { format.string(for: $0) }.joined(separator: "\n")
    }
}
