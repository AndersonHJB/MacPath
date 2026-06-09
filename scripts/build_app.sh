#!/bin/bash
# 生成 Xcode 工程并构建 MacPath.app（含 Finder 扩展，ad-hoc 临时签名）。
set -euo pipefail
APPDIR="$(cd "$(dirname "$0")/../App" && pwd)"
cd "$APPDIR"

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "未找到 xcodegen，请先安装： brew install xcodegen"
  exit 1
fi

echo "==> XcodeGen 生成 MacPath.xcodeproj ..."
xcodegen generate

echo "==> 编译（先不签名）..."
# App Group 能力会让 Xcode 要求配置描述文件；本机无开发者账号，
# 所以先关闭签名编译，再用 codesign 做 ad-hoc 临时签名并嵌入 entitlements。
xcodebuild \
  -project MacPath.xcodeproj \
  -scheme MacPath \
  -configuration Release \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

APP="$APPDIR/build/Build/Products/Release/MacPath.app"
APPEX="$APP/Contents/PlugIns/FinderExtension.appex"

echo "==> ad-hoc 签名（先内层扩展，再外层 App）..."
codesign --force --sign - \
  --entitlements "$APPDIR/FinderExtension/FinderExtension.entitlements" \
  "$APPEX"
codesign --force --sign - \
  --entitlements "$APPDIR/MacPath/MacPath.entitlements" \
  "$APP"

echo "==> 校验签名..."
codesign --verify --deep --strict --verbose=2 "$APP"
echo
echo "==> 构建完成："
echo "    $APP"
echo
echo "下一步："
echo "  1) 把 MacPath.app 拖到「应用程序」文件夹并打开它一次（注册扩展）。"
echo "  2) 系统设置 → 通用 → 登录项与扩展 → 访达扩展，勾选 MacPath。"
echo "  3) 在 App 窗口里选择默认复制格式。"
echo "  4) Finder 中右键文件 / 文件夹 → 「复制路径」。"
