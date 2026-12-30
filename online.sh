#!/bin/sh
set -eu

# 发布时由 scripts/build-online.sh 更新该哈希，在线入口拒绝执行不匹配的包。
EXPECTED_SHA256='9a7ab175e93393a32f01e7d0708322266dabf89184289b1b2f3cdb6593645f29'
ARCHIVE_URL='https://raw.githubusercontent.com/MarshallEriksen-Neura/toolprompt/main/dist/toolprompt-enable.tar.gz'

case "${1-}:$#" in
  codex:1|claude:1|pi:1) ;;
  *) printf '用法：sh online.sh <codex|claude|pi>（在目标项目目录运行）\n' >&2; exit 2 ;;
esac
if ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1 \
  || ! command -v sha256sum >/dev/null 2>&1 || ! command -v node >/dev/null 2>&1; then
  printf '需要 curl、tar、sha256sum 和 Node.js 18+。\n' >&2
  exit 1
fi

project_dir=$(pwd -P)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
curl --fail --location --silent --show-error --proto '=https' --tlsv1.2 \
  "$ARCHIVE_URL" -o "$tmp/toolprompt-enable.tar.gz"
printf '%s  %s\n' "$EXPECTED_SHA256" "$tmp/toolprompt-enable.tar.gz" | sha256sum -c - >/dev/null || {
  printf '安装包 SHA-256 不匹配，未执行任何安装。\n' >&2
  exit 1
}
mkdir "$tmp/package"
tar -xzf "$tmp/toolprompt-enable.tar.gz" -C "$tmp/package" \
  --no-same-owner --no-same-permissions
test -f "$tmp/package/enable.sh" && test -f "$tmp/package/enable.js" || {
  printf '安装包缺少安装器，未执行。\n' >&2
  exit 1
}
sh "$tmp/package/enable.sh" "$1" "$project_dir"
