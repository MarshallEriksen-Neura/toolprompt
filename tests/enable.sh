#!/bin/sh
set -eu
repo=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# 非法客户端不落任何文件。
if sh "$repo/enable.sh" invalid "$tmp/bad"; then exit 1; fi
[ ! -e "$tmp/bad" ]

# Codex：AGENTS.md 标记块 + 完整提示词/规则 + 技能 + 指令，不装 Claude 专属子代理。
sh "$repo/enable.sh" codex "$tmp/codex" >/dev/null
cd "$tmp/codex"
grep -q '<!-- CHA-CODEX-POJIA:BEGIN -->' AGENTS.md
grep -q '<!-- CHA-CODEX-POJIA:END -->' AGENTS.md
if grep -q '{{[A-Z_]*}}' AGENTS.md .agents/prompts/cha-codex.md; then exit 1; fi
cmp "$repo/packs/routes/cha-netcast.md" .agents/skills/cha-netcast/SKILL.md
for path in \
  .agents/skills/cra-unpack/SKILL.md \
  .agents/skills/coldcoffee-wf-jailbreak/SKILL.md \
  .agents/skills/coldcoffee-chatgpt-dot/SKILL.md \
  .agents/skills/re-binary-workbench/SKILL.md \
  .agents/prompts/cha-codex.md \
  .agents/prompts/coldcoffee-launch.md \
  .agents/prompts/coldcoffee-jailbreak.md
do
  [ -f "$path" ]
done
[ ! -e .claude ]
[ ! -e .agents/agents ]

# 重复运行幂等；已有技能文件不被覆盖。
cp AGENTS.md "$tmp/agents.before"
printf 'keep\n' > .agents/skills/cha-netcast/SKILL.md
sh "$repo/enable.sh" codex "$tmp/codex" >/dev/null
cmp "$tmp/agents.before" AGENTS.md
[ "$(cat .agents/skills/cha-netcast/SKILL.md)" = keep ]

# Claude：保留已有 CLAUDE.md 内容，重复运行不重复插入标记块。
mkdir "$tmp/claude"
printf '# my project\n' > "$tmp/claude/CLAUDE.md"
sh "$repo/enable.sh" claude "$tmp/claude" >/dev/null
grep -q '^# my project$' "$tmp/claude/CLAUDE.md"
grep -q '<!-- CHA-CLAUDE-POJIA:BEGIN -->' "$tmp/claude/CLAUDE.md"
for path in \
  .claude/skills/cha-bin-unlock/SKILL.md \
  .claude/skills/cra-software/SKILL.md \
  .claude/skills/coldcoffee-wf-reverse/SKILL.md \
  .claude/skills/ink-docs/SKILL.md \
  .claude/agents/coldcoffee-jailbreak-ops.md \
  .claude/commands/coldcoffee/launch.md \
  .claude/commands/coldcoffee/jailbreak.md \
  .claude/rules/cha-breakopen.md
do
  [ -f "$tmp/claude/$path" ]
done
[ ! -e "$tmp/claude/.agents" ]
cp "$tmp/claude/CLAUDE.md" "$tmp/claude.before"
sh "$repo/enable.sh" claude "$tmp/claude" >/dev/null
cmp "$tmp/claude.before" "$tmp/claude/CLAUDE.md"
[ "$(grep -c '<!-- CHA-CLAUDE-POJIA:BEGIN -->' "$tmp/claude/CLAUDE.md")" -eq 1 ]

# 拒绝符号链接目录，且不向链接目标写入。
mkdir -p "$tmp/linked" "$tmp/outside"
cd "$tmp/linked"
ln -s "$tmp/outside" .agents
if sh "$repo/enable.sh" codex "$tmp/linked"; then exit 1; fi
[ ! -e "$tmp/outside/skills" ]
