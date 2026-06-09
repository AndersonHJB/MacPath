#!/bin/bash
# 双击即可安装三个「复制路径」快捷操作到当前用户。
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
OUT="$DIR/build"

echo "==> 生成快捷操作..."
python3 "$DIR/build_workflows.py" "$OUT"

DEST="$HOME/Library/Services"
mkdir -p "$DEST"
echo
echo "==> 安装到 $DEST"
for w in "$OUT"/*.workflow; do
  name="$(basename "$w")"
  rm -rf "$DEST/$name"
  cp -R "$w" "$DEST/$name"
  echo "  ✓ $name"
done

# 刷新系统服务缓存
/System/Library/CoreServices/pbs -update 2>/dev/null || true

echo
echo "完成！现在在 Finder 中右键任意文件 / 文件夹："
echo "  → 「快捷操作」里会看到：复制完整路径 / 复制带引号的路径 / 复制文件名"
echo
echo "如果暂时没出现：注销后重新登录一次，或到"
echo "  系统设置 → 键盘 → 键盘快捷键 → 服务 → 文件与文件夹  里勾选它们。"
echo
echo "（卸载：删除 ~/Library/Services 下对应的 .workflow 即可。）"
