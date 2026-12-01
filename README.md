# Fondi 0.0.01 (ফন্দি ০.০.০১)

[![CI](https://github.com/asaudola-cmyk/Fondi/actions/workflows/fondi-ci.yml/badge.svg)](https://github.com/asaudola-cmyk/Fondi/actions/workflows/fondi-ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

English | [বাংলা (Bengali)](README.bn.md)

**Fondi (ফন্দি)** is a self-hosted, statically compiled bilingual (English & Bengali) systems programming language built around a **Lean Core Architecture** (Rust/Go model). The compiler (`fondic`), runtime, 3-tier standard library (`utso/{core,alloc,std}` + `utso/`), and developer toolchain (`fondi`, `fondi-pkg`, LSP, formatter, debugger, docs, REPL, ELF inspector) are written cleanly in Fondi and compile directly to machine code with **0% C, 0% libc, 0% LLVM, and 0% Python**.

## Architecture: The 4 Lean Core Pillars

Following the Go/Rust core-repository discipline, this repository contains strictly the 4 language pillars while community packages live externally via decentralized `fondi pkg` (`fondi-pkg`):

1. **Compiler (`src/compiler/` → `fondic`)**:
   - **Frontend**: Unified bilingual English + Bengali (`ফন্দি`) `.fd` parser with soft contextual keywords, Option/Result primitives, string interpolation, `defer` LIFO cleanup, and `match`.
   - **Static Verification Trio**:
     - Zone-Escape Ownership Checker (prevents zone/stack pointer leaks).
     - Mathematical `where` Refinement Prover (`--prove`, e.g. `type Port = i64 where self >= 1 and self <= 65535`).
     - Kavach Transitive Capability Graph (`uses [Io, Fs, Net, Clock, Process, Env, Abi, Silicon, Random]`, enforced via `--kavach`).
   - **Middle-End & Register Allocator (`-O2`)**: Unified SSA IR with bounded E-Graph equality saturation and Chaitin-Briggs `OP_PHI`-coalescing graph-coloring allocation, plus Merkle SHA-256 `.fdg` compilation cache (`--cache-dir`).
   - **Multi-Target Backends**: Linux x86_64 Static-PIE ELF64 (`ET_DYN`, `0 RWE`), ARM64, RISC-V 64, Windows PE32+ (High-Entropy ASLR `0x0160` + `.reloc` + multi-DLL IAT), macOS Mach-O 64, and WebAssembly (`wasi_snapshot_preview1`).
2. **Freestanding Runtime (`src/runtime/`)**: Direct OS syscalls, slab/arena & cycle-aware memory management, native threads (`clone`), and async/fiber scheduling without `libc`.
3. **3-Tier Standard Library (`utso/`)**:
   - `utso/core/` (`option`, `result`, `math`, `slice`, `atomic`, `simd`) — pure zero-allocation primitives.
   - `utso/alloc/` (`zone`, `pool`, `string_sso`, `map_swiss`, `table`) — scoped arenas, 23-byte SSO strings, SwissTable open-addressed maps, and SoA columnar tables.
   - `utso/std/` (`blake3`, `argon2id`, `deflate`, `flow`, `ring_io`, `io`, `fs`, `path`, `env`, `time`, `net`, `crypto`, `json`, `toml`, `abi`, `silicon`, `testing`, `bench`) — capability-tagged high-level modules (`utso/` retained for kernel/boot low-level compatibility).
4. **Core Developer Toolchain (`src/tools/`)**:
   - `fondi` (unified CLI: `init`, `new`, `run`, `build`, `check`, `prove`, `test`, `fmt`, `lsp`, `debug`, `doc`, `repl`, `inspect`, `bench`, `migrate`, `fuzz`, `pkg`, `self-build`).
   - `fondi-pkg` (package & capability manager: `fondi.toml`, `fondi.lock`, SHA-256 Merkle verification, fail-closed capability escalation blocking, Ed25519 signing).
   - `fondi-fmt`, `fondi-lsp`, `fondi-dbg`, `fondi-doc`, `fondi-repl`, `fondi-inspect`, `fondi-build`, `fondi-test`.

## Quick Example (`.fd`)

```fondi
import "core/option"

type Port = i64 where self >= 1 and self <= 65535

fn double_port(p: Port) -> i64 uses []
    return p * 2
end

fn main() -> i64 uses [Io]
    p: Port = 443
    val = some_i64(double_port(p))
    say "Fondi 0.0.01 (ফন্দি) port*2 = " + str(opt_i64_unwrap_or(val, 0))
    return 0
end
```

Run, prove, and compile:

```bash
./bin/fondi run examples/01_hello_bilingual.fd
./bin/fondi prove examples/04_refinement_types_and_proof.fd
./bin/fondi check examples/03_kavach_capabilities.fd
./bin/fondic examples/02_zones_and_tables.fd -O2 -o app && ./app
```

## Build from Source

Zero C compiler, LLVM, or Python required on Linux x86_64:

```bash
git clone https://github.com/asaudola-cmyk/Fondi.git
cd fondi
make
```

### Tests, Lockfile & Install

```bash
# Run the full regression suite (221 tests registered in tests/run_tests.fd)
./bin/fondi test

# Verify deterministic root lockfile & capability policy
./bin/fondi-pkg verify-lock fondi.lock

# Install standalone binaries (all 14 Fondi tools) to ~/.local/bin
./install.sh
```

## Measured Benchmarks (`./bin/fondi bench --quick`)

Run `./bin/fondi bench --quick` on your hardware (`benchmarks/fondi_truth_bench.fd`). Observed results on Linux x86_64:

| Workload | Throughput / Time | Integrity / Notes |
|---|---|---|
| SoA `TableI64` Scan (`2048` rows × `256` passes) | `61 M rows/s` (`8,511 µs`) | Runtime-seeded `CLOCK_MONOTONIC` |
| Pure BLAKE3-256 (`128` × `256 B` blocks) | `7 MB/s` (`4,633 µs`) | Verified RFC/KAT `"abc"` digest |
| `SwissMap` Open-Addressed Lookups (`4,096` probes) | `12,645 K ops/s` (`323 µs`) | `256` keys with tombstone & rehash support |
| `Zone` Bump/Rewind Allocator (`4,000` allocs) | `20,878 K allocs/s` (`191 µs`) | `used_after = 0 B` after rewind |

## Editor Support

Build packages `dist/fondi-language-0.0.1.vsix`:

```bash
make
code --install-extension dist/fondi-language-0.0.1.vsix
```

## Repository Structure

```text
├── src/
│   ├── boot/           # Genesis bootstrap seeds (fondi-seed, fondi-seed.b64)
│   ├── compiler/       # Bilingual frontend, provers, SSA + E-Graph, GraphColor, PE/MachO/ELF/WASM
│   ├── runtime/        # Freestanding runtime, allocator, fiber/thread scheduler
│   ├── toolkit/        # Shared modules for devtools
│   └── tools/          # CLI toolchain (fondi, fondi-pkg, fondi-fmt, fondi-lsp, fondi-dbg, fondi-doc, fondi-repl, fondi-inspect, fondi-build, fondi-test, fondi-convert, fondi-migrate, fondi-os)
├── utso/               # Unified standard library (core/, alloc/, std/, crypto/, net/, os/)
├── tests/              # 221 regression suites (tests/run_tests.fd)
├── examples/           # Flagship .fd showcases (01..06) and additional examples
├── benchmarks/         # fondi_truth_bench.fd & truth_bench_legacy.fd
├── editors/vscode/     # VS Code extension & TextMate grammars (.fd)
├── fondi.toml          # Root workspace manifest
├── fondi.lock          # Deterministic root lockfile verified by fondi-pkg
├── build.fd / src/tools/fondi_build.fd # Pure self-hosted build orchestrator
└── Makefile / build.sh # Stage-3 bootstrap & packaging
```

## Documentation & License

- [Architecture](docs/ARCHITECTURE.md) | [Language Guide](docs/LANGUAGE_GUIDE.md) | [Standard Library](docs/STANDARD_LIBRARY.md) | [Benchmarks](docs/BENCHMARKS.md) | [Contributing](.github/CONTRIBUTING.md)
- MIT License — see [LICENSE](LICENSE).
