# Fondi Benchmarks

This document describes Fondi's benchmark harness (`benchmarks/fondi_truth_bench.fd`), methodology, and how to reproduce measurements locally.

## Methodology

Fondi's benchmark suite (`benchmarks/fondi_truth_bench.fd`, invoked via `./bin/fondi bench`) separates runtime kernels, cryptographic throughput, and scoped memory allocation so compile-time constant folding is never conflated with runtime loop throughput:

1. **Tier I — Compile-Time Algebraic Folding (`O(N)` -> `O(1)`)**
   - Closed-form pure loops evaluated statically at compile time reflect constant folding rather than hardware loop iteration speed.
2. **Tier II — Runtime-Seeded Unfoldable Workloads**
   - Driven by runtime clock/RDTSC seeds (`--quick` and full modes) across columnar SoA filtering (`TableI64`), 256-bit BLAKE3 hashing (`std/blake3`), `SwissMap` open-addressed hash table operations (`alloc/map_swiss`), and scoped `ZoneAllocator` allocation/reclamation (`alloc/zone`).

## Reproducing Locally

```bash
# Build compiler and CLI if not already built
make

# Quick CI verification run
./bin/fondi bench --quick

# Full benchmark run
./bin/fondi bench
```

## Additional Benchmark Sources

- [`benchmarks/fondi_truth_bench.fd`](../benchmarks/fondi_truth_bench.fd) — Canonical Fondi 0.0.01 benchmark executed by `./bin/fondi bench`
- `benchmarks/bench_loop*.fd`, `benchmarks/bench_fib.fd`, `benchmarks/bench_columnstore*.fd` — Micro-benchmarks
- `benchmarks/competitors/` — Reference C, C++, Rust, Go, Zig, TypeScript, JavaScript, Swift, and C# harnesses for local apples-to-apples comparisons
- `benchmarks/rps/` — HTTP request-per-second server harnesses
- `benchmarks/security/` — Network and protocol robustness stress suites

When comparing against C/Rust/Go/Zig locally, compile both sides with identical inputs and runtime-seeded arguments to prevent dead-code elimination, and report median wall time, peak RSS (`/usr/bin/time -v`), and binary size.
