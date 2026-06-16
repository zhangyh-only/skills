#!/usr/bin/env bash
# 编辑任意 *.html 后跑本脚本，重新生成同名 PNG（macOS + Google Chrome headless，2x 高清）。
cd "$(dirname "$0")" || exit 1
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$CHROME" ] || { echo "未找到 Google Chrome"; exit 1; }
# 名称:窗口尺寸（尺寸要略大于内容，避免截断；底部留白可接受）
specs="01-five-layers:940,580 02-three-gates:1040,340 03-runtime-flow:1020,860 04-manifest-install:1000,700"
for s in $specs; do
  name="${s%%:*}"; size="${s##*:}"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --default-background-color=ffffffff --screenshot="$name.png" --window-size="$size" \
    "file://$PWD/$name.html" 2>/dev/null && echo "  ✓ $name.png" || echo "  ✗ $name"
done
