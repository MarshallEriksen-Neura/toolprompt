#!/bin/sh
set -eu
repo=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"

if sh "$repo/install.sh" invalid; then exit 1; fi
[ ! -e .agents ]
[ ! -e .claude ]
for pair in codex:.agents claude:.claude; do
  mkdir "${pair%:*}"
  (
    cd "${pair%:*}"
    sh "$repo/install.sh" "${pair%:*}"
    skills="${pair#*:}/skills"
    cmp "$repo/packs/routes/leaves/ink-docs.md" "$skills/ink-docs/SKILL.md"
    cmp "$repo/packs/local-agent-skills/cyber-hud-frontend-craft.md" "$skills/cyber-hud-frontend-craft/SKILL.md"
    [ "$(find . -type f | wc -l)" -eq 2 ]
    printf 'keep\n' > "$skills/ink-docs/SKILL.md"
    sh "$repo/install.sh" "${pair%:*}"
    [ "$(cat "$skills/ink-docs/SKILL.md")" = keep ]
  )
done

mkdir linked outside
cd linked
ln -s "$tmp/outside" .agents
if sh "$repo/install.sh" codex; then exit 1; fi
[ ! -e "$tmp/outside/skills" ]
