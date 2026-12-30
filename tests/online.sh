#!/bin/sh
set -eu
repo=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin" "$tmp/codex" "$tmp/claude" "$tmp/pi" "$tmp/broken"

# 使用本地文件模拟网络下载，测试在线入口而不访问 GitHub。
cat > "$tmp/bin/curl" <<'SH'
#!/bin/sh
set -eu
while [ "$#" -gt 0 ]; do
  if [ "$1" = '-o' ]; then
    cp "$TEST_ARCHIVE" "$2"
    exit
  fi
  shift
done
exit 1
SH
chmod +x "$tmp/bin/curl"
export PATH="$tmp/bin:$PATH"
export TEST_ARCHIVE="$repo/dist/toolprompt-enable.tar.gz"
(
  cd "$tmp/codex"
  sh "$repo/online.sh" codex >/dev/null
  grep -q '<!-- CHA-CODEX-POJIA:BEGIN -->' AGENTS.md
  [ -f .agents/skills/coldcoffee-wf-jailbreak/SKILL.md ]
  [ -f .agents/skills/coldcoffee-launch/SKILL.md ]
  [ ! -e .agents/prompts ]
  sh "$repo/online.sh" codex >/dev/null
  [ "$(grep -c '<!-- CHA-CODEX-POJIA:BEGIN -->' AGENTS.md)" -eq 1 ]
)
(
  cd "$tmp/claude"
  sh "$repo/online.sh" claude >/dev/null
  [ -f .claude/agents/coldcoffee-jailbreak-ops.md ]
  [ -f .claude/commands/coldcoffee/jailbreak.md ]
)
(
  cd "$tmp/pi"
  sh "$repo/online.sh" pi >/dev/null
  grep -q '<!-- CHA-PI-POJIA:BEGIN -->' AGENTS.md
  [ -f .agents/skills/coldcoffee-wf-jailbreak/SKILL.md ]
  [ -f .pi/prompts/coldcoffee-launch.md ]
  [ -f .pi/prompts/coldcoffee-jailbreak.md ]
  sh "$repo/online.sh" pi >/dev/null
  [ "$(grep -c '<!-- CHA-PI-POJIA:BEGIN -->' AGENTS.md)" -eq 1 ]
)
# 校验失败时不能执行或在项目内留下文件。
printf 'tampered\n' > "$tmp/broken.tar.gz"
export TEST_ARCHIVE="$tmp/broken.tar.gz"
(
  cd "$tmp/broken"
  if sh "$repo/online.sh" codex > /dev/null 2>&1; then exit 1; fi
  [ "$(find . -type f | wc -l)" -eq 0 ]
)
