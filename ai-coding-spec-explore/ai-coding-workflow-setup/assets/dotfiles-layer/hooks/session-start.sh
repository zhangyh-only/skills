#!/usr/bin/env bash
# SessionStart hook —— 会话开始注入项目态地图（当前分支 / 进行中的 openspec change）。stdout 进上下文。
input="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
proj="$(printf '%s' "$input" | jq -r '.cwd // ""')"
[ -z "$proj" ] && proj="${CLAUDE_PROJECT_DIR:-$PWD}"

lines=""
add(){ lines="${lines}$1
"; }

if git -C "$proj" rev-parse >/dev/null 2>&1; then
  br="$(git -C "$proj" branch --show-current 2>/dev/null)"
  [ -n "$br" ] && add "- 当前分支：$br"
fi

cdir="$proj/openspec/changes"
if [ -d "$cdir" ]; then
  for d in "$cdir"/*/; do
    n="$(basename "$d")"; case "$n" in archive|_*) continue ;; esac; [ -d "$d" ] || continue
    [ -f "${d}tasks.md" ] && ! grep -q '\- \[ \]' "${d}tasks.md" 2>/dev/null && continue
    add "- 进行中变更：$n（实现须落在其范围内）"
  done
fi

[ -n "$lines" ] && printf "## 本会话项目态\n%s" "$lines"
exit 0
