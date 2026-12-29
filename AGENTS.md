# Agent Instructions

Always read and apply all four skills below on every task in this repository.

## Mandatory Skills

1. **graphify** — `.agents/skills/graphify/SKILL.md`
   Query the knowledge graph (`graphify-out/`) for architecture, relationships, and impact before raw file searches.
2. **engram** (alias: `ngram`) — `.agents/skills/engram/SKILL.md`
   Follow graduated retrieval: fast path -> light graph query -> medium query + issues -> deep report -> raw file reads last.
3. **caveman** — `.agents/skills/caveman/SKILL.md`
   Respond tersely: answer first, no filler, keep every code block, command, path, number, error, and negation exact.
4. **ponytail** — `.agents/skills/ponytail/SKILL.md`
   Default level `full`. Make the smallest complete change that solves the task. No speculative abstractions or unneeded dependencies. End with 1–2 lines noting what was skipped/unverified and any risk.

## Working Rules

- Read the four `SKILL.md` files at session start or before executing tasks if not already loaded.
- Never hardcode graph metadata (node counts, community IDs) in this file.
- Do not skip validation at trust boundaries, error handling that prevents data loss, security checks, or anything explicitly requested.
- Written artifacts (code, comments, commits, docs, PRs, this file) stay clear plain prose; `caveman` compresses chat replies only.
- Existing `godot-*` skills under `.agents/skills/` remain available for Godot-specific tasks.
