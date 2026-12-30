#!/bin/sh
set -eu

if ! command -v node >/dev/null 2>&1; then
  printf '需要 Node.js 18+ 才能启用破甲/攻击工作流。\n' >&2
  exit 1
fi

source_dir=$(CDPATH='' cd "$(dirname "$0")" && pwd)
exec node "$source_dir/enable.js" "$@"
