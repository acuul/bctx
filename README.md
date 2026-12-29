# bctx

tiny read-only code + config context cli written in pure blood. no edits, no watchers, no c ffi, no `std.Unsafe`.

walks your repo on demand (respecting `.gitignore` and skipping secrets like `.env`/`.pem`/`.key`), caches symbols/refs/imports in `.bctx/index.db` via `sql.sqlite`/`bsqlite` + blake3 hash, and packs only what fits your token budget (`ceil(chars / 4)` with hard clamp).

indexes python, ts/js, java, lua, blood, zig, sql (`create`/`alter table`, views, indexes), json/toml/yaml keys, and markdown headings.

## install

prebuilt binary (linux x86_64, macos arm64):

```sh
curl -fsSL https://raw.githubusercontent.com/ZeengFong/bctx/main/install.sh | sh
```

or build from source (needs blood `0.0.26+` and clang `16+`):

```sh
blood check && blood test && blood build -o ./bctx
```

## commands

plain text by default, add `--json` for structured output.

```sh
bctx list [dir]                                      # files, lang tags, symbol counts
bctx pack "<query>" [--budget 2500] [--root .]       # top body, caller/import sigs, file:line pointers
bctx slice <file> [--symbol s | --lines a:b] [--if-hash h] [--root .]
bctx explain <symbol> [--budget 2500] [--root .]     # def + all call sites
bctx diff-pack [--base ref] [--budget 2500] [--root .] # changed symbols, callers, matching tests
bctx mcp [--root .]                                  # stdio json-rpc 2.0, only `pack` and `slice`
```

when `--if-hash` matches the current file hash, `slice` prints just `UNCHANGED <hash>`.

## numbers

tested on 847 files / 30,782 symbols:
- cold `list`: `1579.56 ms`
- warm `list`: `54.41 ms` (29x faster)
- `pack "explain" --budget 1500`: `879` est tokens (`3514` chars)

## agents

point your agent at [`SKILL.md`](SKILL.md) (13 lines).

## license

mit — see [`LICENSE`](LICENSE).