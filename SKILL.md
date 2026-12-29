---
name: bctx
description: Read-only code and config context engine. Use instead of raw grep/cat to stay inside token budgets.
---
# bctx (strictly read-only — edit with your own tools)

- **Start / orient:** `bctx list [dir]` — `.gitignore`-aware file tree with language tags and symbol counts.
- **Task context:** `bctx pack "<query>" [--budget N]` (default `2500`) — tiered context: full top body, 1-line caller/neighbor signatures, bare `file:line` pointers. Never exceeds `N` tokens.
- **Know a symbol name:** `bctx explain <symbol> [--budget N]` — definition body plus all call sites in one call. Replaces grep + file reads.
- **Targeted read:** `bctx slice <file> [--symbol <name> | --lines <start:end>] [--if-hash <hash>]` — exact slice with hash; returns only `UNCHANGED <hash>` when unmodified.
- **Verify changes:** `bctx diff-pack [--base <ref>] [--budget N]` — modified symbols, direct callers, and matching test files from `git diff`.
- **Machine output:** add `--json` to any CLI command. **MCP:** `bctx mcp` exposes only `pack` and `slice`.
- **Never** use raw `cat` on large files or broad `grep` loops when `pack`, `explain`, or `slice --if-hash` answers in one shot.
