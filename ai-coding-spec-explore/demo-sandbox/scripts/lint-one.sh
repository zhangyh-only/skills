#!/usr/bin/env bash
f="$1"; [ -z "$f" ] && exit 0
case "$f" in
  *.py)
    if grep -nE '(^|[^_A-Za-z])print\(' "$f" >/dev/null 2>&1; then
      echo "规范[A桶]违反：$f 用了调试 print()（见 docs/conventions/code.md）"
      grep -nE '(^|[^_A-Za-z])print\(' "$f" | sed 's/^/    /'
      exit 1
    fi
    python3 -m py_compile "$f" 2>&1 || exit 1 ;;
esac
exit 0
