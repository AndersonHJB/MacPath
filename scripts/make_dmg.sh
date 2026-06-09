#!/bin/bash
# 构建 MacPath.app 并打包成可拖拽安装的 MacPath.dmg。
# 无需开发者账号（ad-hoc 签名）；分发到别的 Mac 时按 DMG 内「安装说明.txt」操作。
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APPDIR="$ROOT/App"
DIST="$ROOT/dist"
APP="$APPDIR/build/Build/Products/Release/MacPath.app"

# 1) 没有构建产物就先构建
if [ ! -d "$APP" ]; then
  echo "==> 未发现已构建的 App，先运行构建..."
  bash "$ROOT/scripts/build_app.sh"
fi

mkdir -p "$DIST"

# 2) 准备打包目录：App + 指向 /Applications 的快捷方式 + 安装说明
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -R "$APP" "$STAGE/MacPath.app"
ln -s /Applications "$STAGE/Applications"

cat > "$STAGE/安装说明.txt" <<'TXT'
MacPath 安装说明
==================================================

第 1 步：安装
  把左边的「MacPath.app」拖到右边的「Applications」文件夹。

第 2 步：首次打开
  打开「应用程序」里的 MacPath。
  如果提示“无法打开，因为无法验证开发者” 或 “已损坏”
  （因为这个 App 没有做苹果公证，属正常现象），二选一解决：
    · 右键点 MacPath.app →「打开」→ 在弹窗里再点一次「打开」；
    · 或打开「终端」，粘贴执行下面这行，然后再打开：
        xattr -dr com.apple.quarantine /Applications/MacPath.app

第 3 步：启用 Finder 扩展（关键，只需一次）
  打开 MacPath，点窗口里的「打开系统设置 → 扩展」按钮；
  在打开的「登录项与扩展」里，找到 **访达扩展** 这一行（不是“快捷操作”那行），
  点它右边的 ⓘ，把 **MacPath** 的开关打开 → 完成。

第 4 步：使用
  在访达里右键任意文件 / 文件夹 → 「复制路径」。
  在 MacPath 窗口里可切换默认复制格式（完整路径 / 带引号 / 仅文件名）。

==================================================
说明：本 App 用 ad-hoc 临时签名，可在任意 Mac 上使用；
上面的“去隔离”步骤只是绕过苹果对未公证 App 的拦截，安全无副作用。
TXT

# 3) 生成 DMG（UDZO 压缩、只读）
OUT="$DIST/MacPath.dmg"
rm -f "$OUT"
hdiutil create \
  -volname "MacPath" \
  -srcfolder "$STAGE" \
  -fs HFS+ \
  -format UDZO \
  -ov \
  "$OUT" >/dev/null

# 4) 给 DMG 也做个 ad-hoc 签名（可选、无副作用）
codesign --force --sign - "$OUT" 2>/dev/null || true

SIZE=$(du -h "$OUT" | cut -f1)
echo
echo "==> 完成：$OUT  ($SIZE)"
echo "    双击挂载后，把 MacPath.app 拖进 Applications 即可。"
echo "    分发到别的 Mac：把这个 .dmg 发过去，按里面的「安装说明.txt」操作。"
