# Contributing to Fondi 0.0.01

Thank you for contributing to Fondi 0.0.01. Keep changes minimal, well-tested, and free of external runtime dependencies. Community packages belong in external repositories managed via `fondi pkg` (`fondi-pkg`), not bundled inside the Lean Core compiler repo.

## Engineering Guidelines

1. **Zero External Runtime Dependencies**: Do not introduce Python, C/libc wrappers, LLVM, or external toolchains into `src/`, `utso/`, `utso/`, `tests/`, `examples/`, `benchmarks/`, or `scripts/`. CI enforces zero `.py`/`.pyc` files across these directories.
2. **Static-PIE & Strict W^X (`0 RWE`)**: Emitted ELF64 binaries must remain `ET_DYN` Static-PIE with zero writable+executable segments.
3. **Bilingual Parity & Safety**: Keep `.fd` English/Bengali keywords consistent, preserve Kavach `uses [...]` and `silicon_*` hardware boundaries.
4. **Lockfile Integrity (`fondi.lock`)**: Verify root lock integrity with `./bin/fondi-pkg verify-lock fondi.lock`.

## Local Development & Verification

```bash
# Bootstrap Stage-3 compiler & build core toolchain
make

# Run all 221 regression suites
./bin/fondi test

# Verify 3-stage deterministic -O2 bootstrap
./bin/fondic src/compiler/driver_cli.fd -O2 -o /tmp/fondic_s2 && chmod +x /tmp/fondic_s2
/tmp/fondic_s2 src/compiler/driver_cli.fd -O2 -o /tmp/fondic_s3 && chmod +x /tmp/fondic_s3
cmp /tmp/fondic_s2 /tmp/fondic_s3

# Verify root lockfile & benchmark
./bin/fondi-pkg verify-lock fondi.lock
./bin/fondi bench --quick
```

## Repository Layout (4 Lean Core Pillars)

- `src/boot/` & `src/compiler/` — Genesis seeds, compiler (`fondic`), provers, SSA + E-Graph + GraphColor, multi-target emitters
- `src/runtime/` — Freestanding syscall & scheduler runtime
- `utso/{core,alloc,std}/` & `utso/` — 3-tier core stdlib & bootstrap compatibility layer
- `src/tools/` — `fondi`, `fondi-pkg`, `fondi-fmt`, `fondi-lsp`, `fondi-dbg`, `fondi-doc`, `fondi-repl`, `fondi-inspect`
- `tests/`, `examples/`, `benchmarks/`, `editors/vscode/`, `docs/`
