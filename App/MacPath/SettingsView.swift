import SwiftUI
import AppKit
import ServiceManagement

private let kWebsite = URL(string: "https://bornforthis.cn")!

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralTab()
                .tabItem { Label("设置", systemImage: "gearshape") }
            AboutTab()
                .tabItem { Label("关于", systemImage: "info.circle") }
        }
        .frame(width: 500, height: 560)
    }
}

// MARK: - 设置页

private struct GeneralTab: View {
    @State private var format: PathFormat = SharedConfig.defaultFormat
    @State private var showSubmenu: Bool = SharedConfig.showSubmenu
    @State private var launchAtLogin: Bool = (SMAppService.mainApp.status == .enabled)
    @State private var loginError: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("MacPath").font(.largeTitle).bold()
                Text("在 Finder 里右键文件 / 文件夹，即可一键复制路径。")
                    .foregroundStyle(.secondary)
            }

            GroupBox("默认复制格式") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker("", selection: $format) {
                        ForEach(PathFormat.allCases) { Text($0.title).tag($0) }
                    }
                    .labelsHidden()
                    .pickerStyle(.radioGroup)
                    .onChange(of: format) { SharedConfig.defaultFormat = $0 }

                    Text("示例： \(example)")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
                .padding(6)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Toggle("在右键菜单显示「复制路径为 ▸」子菜单（可逐项选三种格式）", isOn: $showSubmenu)
                .onChange(of: showSubmenu) { SharedConfig.showSubmenu = $0 }

            Toggle("开机自动启动 MacPath", isOn: $launchAtLogin)
                .onChange(of: launchAtLogin) { setLaunchAtLogin($0) }
            if let loginError {
                Text(loginError).font(.caption).foregroundStyle(.orange)
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("启用 Finder 扩展").font(.headline)
                Text("首次使用需在「系统设置 → 通用 → 登录项与扩展 → 访达扩展」中勾选 MacPath。")
                    .foregroundStyle(.secondary).font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
                Button("打开系统设置 → 扩展") { openExtensionSettings() }
            }

            Spacer(minLength: 0)
        }
        .padding(24)
    }

    private var example: String {
        format.string(for: URL(fileURLWithPath: "/Users/you/Documents/报告.pdf"))
    }

    private func setLaunchAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() }
            else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = "设置开机自启失败：\(error.localizedDescription)（请确认 App 已放入「应用程序」）"
            launchAtLogin = (SMAppService.mainApp.status == .enabled)
        }
    }

    private func openExtensionSettings() {
        let urls = [
            "x-apple.systempreferences:com.apple.ExtensionsPreferences?extensionPointIdentifier=com.apple.FinderSync",
            "x-apple.systempreferences:com.apple.ExtensionsPreferences",
            "x-apple.systempreferences:com.apple.preferences.extensions"
        ]
        for raw in urls where (URL(string: raw).map { NSWorkspace.shared.open($0) } ?? false) { return }
    }
}

// MARK: - 关于页（品牌 / 网站 / 新书 / 招生）

private struct AboutTab: View {
    var body: some View {
        VStack(spacing: 14) {
            Image("BrandLogo")
                .resizable().interpolation(.high)
                .scaledToFit()
                .frame(width: 96, height: 96)

            Text("MacPath").font(.title).bold()
            Text("v1.0 · 右键复制文件 / 文件夹路径")
                .font(.callout).foregroundStyle(.secondary)

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                infoRow("作者", trailing: Text("AIYC · AndersonHJB"))
                infoRow("网站", trailing: Link("bornforthis.cn", destination: kWebsite))
                infoRow("新书", trailing: Text("《编程启蒙：思维与代码》"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            GroupBox {
                VStack(alignment: .leading, spacing: 6) {
                    Label("长期招收 编程 / AI 私教学生", systemImage: "graduationcap.fill")
                        .font(.headline)
                    Text("想系统学习编程或 AI？欢迎联系作者，一对一私教，按你的目标定制路线。")
                        .font(.callout).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Link("了解更多 / 报名 → bornforthis.cn", destination: kWebsite)
                        .font(.callout)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
            }

            Spacer(minLength: 0)
        }
        .padding(24)
    }

    private func infoRow(_ label: String, trailing: some View) -> some View {
        HStack(spacing: 12) {
            Text(label)
                .frame(width: 48, alignment: .leading)
                .foregroundStyle(.secondary)
            trailing
            Spacer(minLength: 0)
        }
    }
}
