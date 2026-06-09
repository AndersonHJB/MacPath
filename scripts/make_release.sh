#!/bin/bash
# 一键产出可发布的安装包：
#   dist/MacPath.dmg                  —— 独立 App（方式 B）
#   dist/MacPath-QuickActions.zip     —— 快捷操作（方式 A，免装 App、免 Python）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
mkdir -p "$DIST"

echo "==> 1/2 构建 DMG ..."
bash "$ROOT/scripts/make_dmg.sh" >/dev/null
echo "    dist/MacPath.dmg"

echo "==> 2/2 打包 QuickAction（纯 shell 安装器，终端用户无需 Python）..."
QA="$DIST/MacPath-QuickActions"
rm -rf "$QA"; mkdir -p "$QA"
python3 "$ROOT/QuickAction/build_workflows.py" "$QA" >/dev/null   # 预生成 3 个 .workflow

cat > "$QA/安装.command" <<'EOF'
#!/bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/Library/Services"; mkdir -p "$DEST"
for w in "$DIR"/*.workflow; do
  [ -e "$w" ] || continue
  name="$(basename "$w")"; rm -rf "$DEST/$name"; cp -R "$w" "$DEST/$name"; echo "  ✓ 已安装 $name"
done
/System/Library/CoreServices/pbs -update 2>/dev/null || true
echo
echo "完成！访达里右键文件 / 文件夹 → 「快捷操作」即可看到三种复制。"
echo "若没立刻出现：注销重新登录一次即可。"
EOF

cat > "$QA/卸载.command" <<'EOF'
#!/bin/bash
set -euo pipefail
DEST="$HOME/Library/Services"
for n in "复制完整路径.workflow" "复制带引号的路径.workflow" "复制文件名.workflow"; do
  [ -d "$DEST/$n" ] && rm -rf "$DEST/$n" && echo "  ✓ 已删除 $n"
done
/System/Library/CoreServices/pbs -update 2>/dev/null || true
echo "已卸载。"
EOF

cat > "$QA/使用说明.txt" <<'EOF'
MacPath 快捷操作（免安装 App 版）
==================================
1) 双击「安装.command」。
   首次若被安全性拦截：系统设置 → 隐私与安全性 → 点“仍要打开”，再双击一次。
2) 在访达里右键任意文件 / 文件夹 → 「快捷操作」：
   复制完整路径 / 复制带引号的路径 / 复制文件名。（多选时每个路径一行）
3) 卸载：双击「卸载.command」。

作者：AIYC · https://bornforthis.cn
新书《编程启蒙：思维与代码》｜ 长期招收 编程 / AI 私教学生，详见 bornforthis.cn
EOF

chmod +x "$QA/安装.command" "$QA/卸载.command"

cd "$DIST"
rm -f MacPath-QuickActions.zip
ditto -c -k --sequesterRsrc --keepParent MacPath-QuickActions MacPath-QuickActions.zip
echo "    dist/MacPath-QuickActions.zip"

echo
echo "==> 发布物已就绪："
ls -lh "$DIST"/MacPath.dmg "$DIST"/MacPath-QuickActions.zip | awk '{print "   "$5"\t"$NF}'
