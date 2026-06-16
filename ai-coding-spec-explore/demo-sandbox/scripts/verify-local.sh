#!/usr/bin/env bash
set -e
python3 -m py_compile src/greeting.py
out="$(python3 -c "import sys;sys.path.insert(0,'src');import greeting;print(greeting.greet('world'))")"
echo "  冒烟输出: $out"
echo "$out" | grep -q "Hello" || { echo "  冒烟失败：问候语必须含 'Hello'"; exit 1; }
