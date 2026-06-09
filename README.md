<div align="center">

<img src="docs/aiyc.png" width="120" alt="AIYC logo">

# MacPath

**在 Finder 右键，一键复制文件 / 文件夹路径**

作者：[AIYC · AndersonHJB](https://bornforthis.cn) ｜ 新书《编程启蒙：思维与代码》
🎓 **长期招收 编程 / AI 私教学生** —— 详见 [bornforthis.cn](https://bornforthis.cn)

</div>

---

在 Finder 中右键任意文件或文件夹，把路径复制到剪贴板。支持三种格式，可设默认：

| 格式 | 示例 |
| --- | --- |
| 完整路径 | `/Users/you/Documents/报告.pdf` |
| 带引号的路径 | `"/Users/you/My Folder/报告.pdf"`（路径含空格，终端粘贴更安全） |
| 仅文件名 | `报告.pdf` |

选中多个文件时，每个路径占一行。中文 / Unicode 文件名也能正确复制。

提供**两种方式**，按需选用：

- **方式 A — 快捷操作（推荐，最易分发）**：下载、双击安装，无需开发者账号、无需启用扩展，任意 Mac 直接用。
- **方式 B — 独立 App（带设置界面）**：真正的 `.app`，右键菜单里直接显示「复制路径」，可在窗口里改默认格式、开机自启。

---

## ⬇️ 下载安装

前往 **[Releases 页面](https://github.com/AndersonHJB/MacPath/releases/latest)** 下载：

### 方式 A：快捷操作（推荐 / 最简单）
1. 下载 **`MacPath-QuickActions.zip`** → 解压。
2. 双击里面的 **`安装.command`**。
   （首次若被安全性拦截：系统设置 → 隐私与安全性 → 点“仍要打开”，再双击一次。）
3. 完成！访达里右键文件 / 文件夹 → **快捷操作** → 复制完整路径 / 带引号 / 文件名。
   - 卸载：双击 `卸载.command`。

> 没立刻出现？注销重新登录一次即可（刷新系统服务缓存）。

### 方式 B：独立 App
1. 下载 **`MacPath.dmg`** → 双击挂载 → 把 **MacPath.app** 拖进 **Applications**。
2. **首次打开**：右键点 `MacPath.app` →「打开」→ 弹窗再点一次「打开」。
   （未做苹果公证的正常提示；或在终端执行
   `xattr -dr com.apple.quarantine /Applications/MacPath.app`）
3. **启用扩展**：打开 MacPath → 点「打开系统设置 → 扩展」→ 在 **访达扩展** 那一行
   （不是“快捷操作”那行）把 **MacPath** 开关打开。
4. 访达里右键文件 / 文件夹 → **复制路径**。

---

## 📖 使用

- **右键直接复制**：选中一个或多个文件 / 文件夹 → 右键 → 复制路径。
- **切换格式**：在 MacPath 窗口「设置」页选默认格式；或在右键的「复制路径为 ▸」子菜单里逐次选择。
- **开机自启**：MacPath「设置」页可勾选（可选，扩展本身不需要它常驻）。

## 🛠 常见问题

| 问题 | 解决 |
| --- | --- |
| App 提示“无法验证开发者 / 已损坏” | 右键→打开；或 `xattr -dr com.apple.quarantine /Applications/MacPath.app` |
| 右键没有「复制路径」 | 方式 B：确认在 **访达扩展** 里开了开关，并重启访达（`killall Finder`）|
| 「快捷操作」里没看到 | 方式 A：注销重新登录一次；或在 系统设置→键盘→键盘快捷键→服务 里勾选 |
| 找不到 MacPath 扩展 | 「快捷操作」和「访达扩展」是两个不同列表，App 的右键扩展在 **访达扩展** |
| 中文路径乱码 | 已内置 UTF-8 处理，不会乱码 |

---

## 👩‍💻 从源码构建（开发者）

需要 [XcodeGen](https://github.com/yonsm/XcodeGen)（`brew install xcodegen`）与 Xcode。

```bash
bash scripts/build_app.sh      # 生成 Xcode 工程并构建 MacPath.app（ad-hoc 签名）
bash scripts/make_dmg.sh       # 打包 dist/MacPath.dmg
bash scripts/make_release.sh   # 同时产出 DMG + QuickActions.zip（用于发 Release）
python3 App/MacPath/make_icon.py   # 重新生成 App 图标
```

也可直接打开 `App/MacPath.xcodeproj` 在 Xcode 里运行。

> 本仓库无 Apple 开发者证书，使用 **ad-hoc 临时签名**：本机可直接用；分发到别的 Mac 需按上面的“去隔离”步骤。要做到“双击零警告”需注册 Apple Developer 账号做 Developer ID 签名 + 公证。

## 📁 目录结构
```
MacPath/
├── QuickAction/          # 方式 A：快捷操作（.workflow 生成 + 安装脚本）
├── App/                  # 方式 B：独立 App 源码 + XcodeGen 配置
│   ├── project.yml
│   ├── Shared/PathFormatter.swift   # 三种格式 + 共享设置（App Group）
│   ├── MacPath/          # 容器 App（SwiftUI 设置 / 关于页 / 图标）
│   └── FinderExtension/  # Finder Sync 扩展（右键菜单）
├── scripts/              # build_app / make_dmg / make_release
└── docs/                 # 图片等
```

## ⚙️ 工作原理
- **方式 A**：Automator「快捷操作 / 服务」(`.workflow`)，接收 Finder 选中的文件作为参数，跑一小段 shell 用 `pbcopy` 写入剪贴板。
- **方式 B**：[`FIFinderSync`](https://developer.apple.com/documentation/findersync) 扩展，监控根目录 `/` 对所有文件生效；菜单点击读取选中项 URL 写入剪贴板。设置通过 **App Group** 在容器 App 与扩展间共享。

## 📄 License
[MIT](LICENSE) © 2026 AIYC (AndersonHJB) · [bornforthis.cn](https://bornforthis.cn)
