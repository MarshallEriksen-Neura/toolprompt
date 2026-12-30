#!/bin/sh
set -eu

case "${1-}:$#" in
  codex:1) config_dir=.agents ;;
  claude:1) config_dir=.claude ;;
  *) printf '用法：sh %s <codex|claude>（在目标项目目录运行）\n' "$0" >&2; exit 2 ;;
esac

source_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)

# 只安装明确列出的通用技能，不递归扫描归档。
for relative in \
  packs/routes/leaves/ink-docs.md \
  packs/local-agent-skills/cyber-hud-frontend-craft.md
do
  name=${relative##*/}
  target="$config_dir/skills/${name%.md}"
  for dir in "$config_dir" "$config_dir/skills" "$target"; do
    if [ -L "$dir" ]; then
      printf '拒绝写入符号链接目录：%s\n' "$dir" >&2
      exit 1
    fi
    mkdir -p "$dir"
  done
  target="$target/SKILL.md"
  if [ -L "$target" ] || { [ -e "$target" ] && [ ! -f "$target" ]; }; then
    printf '拒绝写入非普通文件：%s\n' "$target" >&2
    exit 1
  fi
  if [ -f "$target" ]; then
    printf '已存在，跳过：%s\n' "$target"
    continue
  fi
  (set -C; cat < "$source_dir/$relative" > "$target")
  printf '已安装：%s\n' "$target"
done
