# Fondi Architecture

This document describes the architecture of the Fondi 0.0.01 (`fondic` / `fondi`) self-hosted compiler, freestanding runtime, static verification passes, and 3-tier standard library.

## 1. Lean Core Repository & 4 Pillars

Following the Rust/Go core-repository discipline, the repository contains strictly four core components while external packages live outside the compiler tree via `fondi-pkg`:

1. **Compiler (`src/compiler/` -> `bin/fondic`, compat `bin/fondic`)**
2. **Freestanding Runtime (`src/runtime/`)**
3. **Standard Library (`utso/{core,alloc,std}` + `utso/`)**
4. **Developer Toolchain (`src/tools/` -> `fondi`, `fondi-pkg`, `fondi-fmt`, `fondi-lsp`, `fondi-dbg`, `fondi-doc`, `fondi-repl`, `fondi-inspect`, `fondi-build`, `fondi-test`)**

## 2. Self-Hosting Compiler Pipeline

Fondi compiles `.fd` and `.fd` source files directly to native machine code without GCC, Clang, LLVM, or `libc`. The compiler boots deterministically through a 3-stage self-hosting bootstrap starting from `src/boot/fondi-seed`.

```text
Source (.fd / .fondi / .ফন্দি / .fd)
   |
   v
[1. Module Bundler & Lexer]        src/compiler/frontend/lexer.fd
   |  Resolves imports (`core/*`, `alloc/*`, `std/*`, `utso/*`, local files);
   |  unifies English, Bengali, and @-directive tokens + Bengali numerals
   v
[2. Parser & AST Construction]     src/compiler/frontend/parser.fd
   |  Parses strict `.fd` signatures, zones, tables, `uses`, `where`, and `.fd` forms
   v
[3. Static Verification Trio]      src/compiler/semantics/
   |  Zone-escape ownership checks, static `where` refinement prover (`--prove`),
   |  and transitive Kavach capability graph (`--kavach`) + `silicon_*` boundary
   v
[4. SSA Middle-End & Regalloc]     src/compiler/middleend/
   |  AST -> SSA IR, bounded E-Graph equality saturation (`-O2`),
   |  Chaitin-Briggs OP_PHI-coalescing graph coloring, Merkle `.fdg` cache (`--cache-dir`)
   v
[5. Target Codegen & Formats]      src/compiler/backend/
      ├── x86_64   -> Static-PIE ELF64 (Linux), PE32+ (Windows + ASLR/.reloc), Mach-O 64, Multiboot2
      ├── ARM64    -> AArch64 ELF64 / Mach-O + NEON direct SSA lowering
      ├── RISC-V   -> RV64 ELF64 + direct SSA lowering + in-process RV64 VM (`--run-rv64`)
      ├── WASM     -> WebAssembly (`wasi_snapshot_preview1` / standalone HTML)
      └── ELF Rel  -> ET_REL `.o` object emission + pure native linker (`fondic link`)
```

### Bootstrap Determinism & Binary Security Invariants

- **Stage 1 -> Stage 2 -> Stage 3 equivalence**: `fondi-seed` builds Stage 1, Stage 1 builds `-O2` Stage 2, and Stage 2 builds `-O2` Stage 3. CI verifies byte-for-byte identity (`cmp fondic_s2 fondic_s3`).
- **Static-PIE & W^X (`0 RWE`)**: Emitted Linux ELF64 executables are static `ET_DYN` PIE binaries with zero dynamic interpreter (`ld.so` / `libc`) and zero `RWE` writable+executable program headers.
- **Incremental Builds**:
  - `--cache-dir=<dir>` (or `fondi build -i <file.fd>`) stores Merkle SHA-256 `.fdg` compilation caches.
  - Multi-file `fondi build a.fd b.fd -o app` caches content/compiler/flag-keyed `.o` object files under `.fondi-cache/` and links unchanged objects directly via `fondic link`.

## 3. Memory Model & Safety

Fondi coordinates deterministic lexical regions, segregated slab allocation, and conservative mark-sweep reclamation over raw Linux `SYS_mmap` / `SYS_madvise(MADV_DONTNEED)`:

1. **Lexical `zone` Arenas (`utso/alloc/zone.fd`)**: Stack-disciplined LIFO bump arenas reclaimed in `O(1)` at zone exit, guarded against pointer escape in the compiler's zone-escape checker.
2. **Columnar `table` & Alloc Containers (`utso/alloc/{table,pool,string_sso,map_swiss}.fd`)**: Structure-of-Arrays (SoA) tables, fixed-stride pools, 23-byte Small-String Optimization (`SsoString`), and open-addressed SwissTable hash maps (`SwissMap`).
3. **Magic-XOR Slab + Mark-Sweep GC (`_fondi_user_alloc` / `_fondi_gc_collect`)**: 9-class segregated slab + large-block allocator with ERMS zero-on-reuse, double-free guards, and `MADV_DONTNEED` physical page return.
4. **Kavach Capability Graph**: Functions declare explicit effects (`uses [Io, Fs, Net, Clock, Process, Env, Abi, Silicon, Random]`), verified transitively across call edges; `--kavach` also confines raw hardware ops (`syscall`, `mem_write`, `mem_read`) to `silicon_*` / `সিলিকন_*` functions.

## 4. Cryptography, Networking, W^X & Storage (`utso/`)

- **Signed W^X Capsules & Native Dynamic Loader**: `utso/core/kavach_capsule.fd` (`LPKC` Ed25519-signed code pages transitioned `RW -> RX`) and `utso/core/ffi_native.fd` (ELF64 `.so` loader + System V AMD64 `c_abi_call.fd`).
- **Cryptographic Primitives**: BLAKE3 (`std/blake3`), Argon2id (`std/argon2id`), DEFLATE (`std/deflate`), SHA-256/512, AES-128/256-GCM, ChaCha20-Poly1305, X25519, Ed25519, NIST P-256/P-384 ECDSA, RSA-PSS, and X.509 validation (`utso/crypto/`).
- **Concurrency & I/O**: Structured concurrency (`std/flow`), Linux `io_uring` ring driver (`std/ring_io`), futex mutexes/condvars/rwlocks, `CLONE_VM` worker pools, TLS 1.3 client/server, HTTP/1.1 + HTTP/2 (`h2`/`h2c`), WebSockets, and CRC-32 WAL key-value storage (`utso/core/db.fd`).

## 5. Package & Supply-Chain Integrity (`fondi-pkg`)

`fondi-pkg` (`src/tools/fondi_pkg.fd`) manages external dependencies declared in `fondi.toml`:

- Computes SHA-256 Merkle digests over package files and writes deterministic `fondi.lock`.
- Enforces fail-closed capability least-privilege policy (blocking dependencies that declare capabilities outside root `allowed_capabilities`).
- Supports RFC 8032 Ed25519 package signing and signature verification (`fondi-pkg sign`, `fondi-pkg verify`, `fondi-pkg verify-lock fondi.lock`).
