#!/bin/bash
# 双击即可卸载三个「复制路径」快捷操作。
set -euo pipefail
DEST="$HOME/Library/Services"
for name in "复制完整路径.workflow" "复制带引号的路径.workflow" "复制文件名.workflow"; do
  if [ -d "$DEST/$name" ]; then
    rm -rf "$DEST/$name"
    echo "  ✓ 已删除 $name"
  fi
done
/System/Library/CoreServices/pbs -update 2>/dev/null || true
echo "已卸载。"
