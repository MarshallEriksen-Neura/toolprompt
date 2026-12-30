#!/bin/sh
set -eu

repo=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
cd "$repo"

# 仅打包安装器实际需要的文件；产物不含 Git 历史、文档或测试。
if [ -n "$(find packs sources -type l -print -quit)" ] || [ -L enable.sh ] || [ -L enable.js ]; then
  printf '拒绝打包符号链接资源。\n' >&2
  exit 1
fi
mkdir -p dist
if [ -L dist ] || [ -L dist/toolprompt-enable.tar.gz ]; then
  printf '拒绝写入符号链接构建目录或产物。\n' >&2
  exit 1
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
tar --sort=name --mtime='@0' --owner=0 --group=0 --numeric-owner \
  -cf "$tmp/package.tar" enable.sh enable.js sources/strike-suite.js packs
gzip -n -c "$tmp/package.tar" > "$tmp/toolprompt-enable.tar.gz"
sha=$(sha256sum "$tmp/toolprompt-enable.tar.gz" | cut -d ' ' -f 1)
mv "$tmp/toolprompt-enable.tar.gz" dist/toolprompt-enable.tar.gz

# 在线入口固定包哈希；更新产物时同步更新它，避免执行意外版本。
sed "s/^EXPECTED_SHA256=.*/EXPECTED_SHA256='$sha'/" online.sh > dist/online.sh
chmod +x dist/online.sh
mv dist/online.sh online.sh
printf '已生成 dist/toolprompt-enable.tar.gz（SHA-256: %s）\n' "$sha"
