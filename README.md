# `cluster-git` — Cluster Translation of `git/git` via IR (`cluster-anything` + `cl-il`)

This repository contains a working, compiled **Cluster (`.cl`)** implementation of core Git backed by real **LLVM IR -> Cluster IR (`cl-il lift`)** lifted modules from upstream [`git/git`](https://github.com/git/git.git) (`d33fd98`) and verified for full repository interoperability with system `git`.

## Architecture: LLVM-IR Lifted Algorithms + Cluster Git Engine

### 1. Upstream `git/git` Modules Lifted via `clang -S -emit-llvm -O1` -> `cl-il lift`

| Upstream C Source (`git/git`) | Lifted Cluster Module | Runtime / Verification Status |
|---|---|---|
| `varint.c` | [src/ir/varint.cl](src/ir/varint.cl) | **Active in runtime** (`encode_varint` / `decode_varint` wired into [src/core/packfile.cl](src/core/packfile.cl); tested in unit suite) |
| `levenshtein.c` | [src/ir/levenshtein.cl](src/ir/levenshtein.cl) | **Active in runtime** (`levenshtein` wired into [src/main.cl](src/main.cl) for unknown-command suggestions; tested in unit suite & CLI) |
| `sha256/block/sha256.c` | [src/ir/sha256.cl](src/ir/sha256.cl) | **Active in runtime** (`blk_SHA256_Init` verified in [src/core/hash.cl](src/core/hash.cl) & unit suite; full transform compiled) |
| `hex-ll.c` | [src/ir/hex_ll.cl](src/ir/hex_ll.cl) | Compiled & type-checked (`cl check` pass) |
| `linear-assignment.c` | [src/ir/linear_assignment.cl](src/ir/linear_assignment.cl) | Compiled & type-checked (`cl check` pass) |
| IR C runtime compat shims | [src/ir/git_ir_compat.cl](src/ir/git_ir_compat.cl) | `die` / `BUG_fl` shims used by lifted `src/ir/*.cl` modules |

### 2. Core Engine & Builtin Subsystems

| Module | Capabilities |
|---|---|
| [src/core/strbuf.cl](src/core/strbuf.cl) | Binary-safe byte buffers, BE/LE integer encoding, hex formatting, NUL-safe file I/O |
| [src/core/hash.cl](src/core/hash.cl) | Binary-safe SHA-1 digest & canonical `<type> <size>\0<payload>` Git object hashing |
| [src/core/zlib_codec.cl](src/core/zlib_codec.cl) | Zlib compress/decompress & CRC32 via `std/compress` |
| [src/core/repository.cl](src/core/repository.cl) | `.git` directory discovery, repository initialization |
| [src/core/object_file.cl](src/core/object_file.cl) | Loose object read/write (`blob`, `tree`, `commit`, `tag`) |
| [src/core/read_cache.cl](src/core/read_cache.cl) | Binary `.git/index` DIRC v2 reader/writer with 20-byte SHA-1 checksum trailer |
| [src/core/refs.cl](src/core/refs.cl) | `HEAD`, `refs/heads/*`, `refs/tags/*`, packed refs, `HEAD~N` resolution |
| [src/core/xdiff.cl](src/core/xdiff.cl) | LCS unified line diff engine |
| [src/core/packfile.cl](src/core/packfile.cl) | `PACK` v2 serializer (`pack_build_v2`), `pkt-line` codec, `ir/varint` bridge |
| [src/builtin/plumbing.cl](src/builtin/plumbing.cl) | `init`, `hash-object`, `cat-file`, `update-index`, `write-tree`, `commit-tree`, `read-tree`, `ls-files`, `ls-tree`, `rev-parse`, `update-ref`, `symbolic-ref`, `show-ref` |
| [src/builtin/porcelain.cl](src/builtin/porcelain.cl) | `add`, `commit`, `status`, `log`, `branch`, `checkout`, `tag`, `reset`, `diff`, `rm`, `remote` |
| [src/main.cl](src/main.cl) | CLI entrypoint + IR-backed typo correction (`--version`, `--help`, 24 commands) |

## Build & Verify

```sh
cl check src/main.cl
cl check tests/test_git.cl
cl build src/main.cl -O2 -o bin/cluster-git
cl build tests/test_git.cl -o /tmp/test_git.out && /tmp/test_git.out
```

See [CONVERT_REPORT.md](CONVERT_REPORT.md) for the IR migration plan summary and upstream feature parity boundaries.

