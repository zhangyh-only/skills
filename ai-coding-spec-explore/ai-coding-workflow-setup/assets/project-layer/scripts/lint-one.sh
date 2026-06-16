#!/usr/bin/env bash
# 语言适配器 —— 整套工作流里唯一按语言分叉的地方。
# 被全局 hook lint-changed.sh 调用：传入刚改的单个文件，跑对应语言的检查器。
# 约定：检查通过 exit 0；不通过 exit 非0 并把问题打到 stdout/stderr。
# 工具未安装 → exit 0 跳过（不阻断编码）。按你的项目实际命令调整每个分支即可。

f="$1"
[ -z "$f" ] && exit 0

case "$f" in
  *.java)
    command -v mvn >/dev/null 2>&1 || exit 0
    # 按文件粒度跑 Checkstyle（行级规范）。架构/依赖规则建议用 ArchUnit 测试 + CI，不放这里。
    mvn -q -o checkstyle:check 2>&1
    ;;
  *.ts|*.tsx|*.js|*.jsx)
    command -v npx >/dev/null 2>&1 || exit 0
    npx --no-install eslint "$f" 2>&1
    ;;
  *.py)
    command -v ruff >/dev/null 2>&1 || exit 0
    ruff check "$f" 2>&1
    ;;
  *.go)
    command -v golangci-lint >/dev/null 2>&1 || exit 0
    golangci-lint run 2>&1
    ;;
  *)
    exit 0
    ;;
esac
