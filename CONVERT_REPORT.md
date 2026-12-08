# Cluster-Anything IR Conversion Report (`git/git` -> `cluster-git`)

## Upstream Source Analysis

- **Upstream Repository**: `https://github.com/git/git.git` at commit `d33fd98`
- **Pipeline**: `cluster-anything convert --lang c --ir-mode hybrid` + `clang -S -emit-llvm -O1` -> `cl-il lift`
- **Full Upstream Scan** (saved in [.ir_migration/MIGRATION_PLAN.json](.ir_migration/MIGRATION_PLAN.json)):
  - `713` C modules planned across `33` topological waves
  - `85` external dependency mappings detected

## What Was Automatically Lifted via LLVM IR (`src/ir/*.cl`)

Because full upstream `git/git` relies directly on POSIX `<unistd.h>` / `FILE*` / `mmap` / OpenSSL / complex C global jump-tables (`@sane_ctype`), the algorithmic core modules were lifted through the LLVM IR -> `cl-il lift` pipeline and type-checked with `cl check`, while repository storage/CLI subsystems are implemented cleanly in pure Cluster (`src/core/`, `src/builtin/`, `src/main.cl`):

- [src/ir/varint.cl](src/ir/varint.cl) (`encode_varint`, `decode_varint`) — called by [src/core/packfile.cl](src/core/packfile.cl)
- [src/ir/levenshtein.cl](src/ir/levenshtein.cl) (`levenshtein`) — called by [src/main.cl](src/main.cl) for unknown command suggestions
- [src/ir/sha256.cl](src/ir/sha256.cl) (`blk_SHA256_Init`, `blk_SHA256_Update`, `blk_SHA256_Transform`, `blk_SHA256_Final`) — verified via `git_ir_sha256_init_verify()` in [src/core/hash.cl](src/core/hash.cl)
- [src/ir/hex_ll.cl](src/ir/hex_ll.cl) — compiled & type-checked
- [src/ir/linear_assignment.cl](src/ir/linear_assignment.cl) — compiled & type-checked
- [src/ir/git_ir_compat.cl](src/ir/git_ir_compat.cl) — `die` / `BUG_fl` compatibility shims

## Verification Summary

- `cl check src/main.cl` & `cl check tests/test_git.cl`: passed
- Unit & IR test suite (`tests/test_git.cl`): `ALL_CLUSTER_GIT_UNIT_AND_IR_TESTS=PASS`
- Forward interoperability (`cluster-git` repo -> `git fsck --full`, `git status`, `git log`, `git ls-tree`): passed cleanly
- Reverse interoperability (`git` repo -> `cluster-git status`, `diff`, `log`, `cat-file`, `checkout`, `branch`, `reset`, `hash-object`, `show-ref` -> `git fsck --full`): passed cleanly

## Unported Upstream Capabilities (Current Scope Boundaries)

- `git config` CLI builtin, `git merge` / `rebase`, `git clone` / `fetch` / `push` over HTTP/SSH transport, delta-compressed packfile unpacking, and submodules are not yet included in this release.
