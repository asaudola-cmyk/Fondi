# Changelog

All notable changes to the **Fondi `0.0.01`** (`ফন্দি ০.০.০১`) programming language are documented in this file.

## [0.0.01] — Current Release (`main`)

### Compiler, Frontend & Static Verification
- **Self-Hosted Bilingual Compiler (`fondic`)**:
  - Zero external C, libc, GCC, LLVM, or Python dependencies; deterministic 3-stage Static-PIE (`ET_DYN`) bootstrap with strict W^X enforcement (`0` `RWE` segments).
  - Canonical `.fd` / `.fondi` / `.ফন্দি` frontend syntax supporting both English and Bengali keywords (`fn`/`কাজ`, `if`/`যদি`, `while`/`যতক্ষণ`, `return`/`ফেরত`, `say`/`বলো`, `region`/`অঞ্চল`).
  - Tagged `enum` ADTs (`Result<T, E>`, `Option<T>`), compile-time monomorphized generics, scoped modules (`pub` visibility + `alias::sym`), value-returning `match`, capturing closures with boxed mutable upvalues, and scoped `region ... end` arenas with OS `SYS_madvise(MADV_DONTNEED)` page return.
  - Static Verification Trio: lexical `zone` escape ownership analysis, static `where` refinement prover (`--prove` / `fondi prove`), and transitive Kavach capability enforcement (`uses [Io, Fs, Net, Clock, Process, Env, Abi, Silicon, Random]`, `--kavach`).
  - Optimizing SSA Middle-End with bounded E-Graph equality saturation (`pass_egraph.fd`), Chaitin-Briggs graph coloring register allocation, Merkle SHA-256 `.fdg` incremental cache (`--cache-dir`), and DWARF v4 debug info (`-g`).

### Multi-Architecture Backends
- **Linux `x86_64` ELF64**: Static-PIE executables, native `.so` shared library emission & dynamic `.so` loader (`ffi_native.fd`), System V AMD64 C-ABI (`XMM0..XMM7`), AVX2/AVX-512/AMX intrinsics, and zero-overhead `LSYM0` stack traces.
- **Windows `x86_64` PE32+**: Standalone executables with `KERNEL32.DLL` IAT linking, `IMAGE_DLLCHARACTERISTICS_HIGH_ENTROPY_VA` ASLR, complete `IMAGE_REL_BASED_DIR64` `.reloc` fixups (inclusive of section bounds), and 16MB reserved / 4MB committed stack for self-hosting `fondic.exe`.
- **macOS Apple Silicon `ARM64` & `x86_64` Mach-O**: PIE `ADRP`+`ADD` relocation, Darwin XNU BSD syscall lowering, `__LINKEDIT` symbol table, and embedded SHA-256 `LC_CODE_SIGNATURE` ad-hoc SuperBlob.
- **Linux `ARM64`, `RISC-V 64`, `WebAssembly (WASM)` & Bare-Metal**: Full closure/dict/buffer parity across ARM64 & RISC-V 64 (with built-in pure-Fondi RV64 VM `--run-rv64`), standalone WebAssembly SIMD128 emitter, and Multiboot2 OS unikernel generator (`fondi-os`).

### Unified Standard Library (`utso/`)
- Consolidated the entire pure-Fondi standard library cleanly under `utso/` (`core/`, `alloc/`, `std/`, `crypto/`, `net/`, `os/`, `cpu/`, `io/`, `bare/`, `sys/`, `silicon/`, `tools/`):
  - `utso/alloc`: `Zone`, `TableI64` SoA columnar engine, `SwissMap` open-addressed hashmap.
  - `utso/core`: `StrDict` Robin-Hood hashmap, `f64` RFC 8259 JSON parser, `ByteBuffer`, futex mutex/condvar/rwlock/ThreadPool, CRC-32 WAL key-value DB, software ARGB8888 2D rasterizer.
  - `utso/crypto`: Pure-Fondi SHA-256, SHA-512, BLAKE3-256, AES-GCM/CTR, ChaCha20-Poly1305, X25519, RFC 8032 Ed25519, and TLS 1.3 client/server.
  - `utso/net` & `utso/os`: `epoll`/`io_uring` reactors, HTTP/1.1, HTTP/2 (`h2`/`h2c`), SSE streaming, RFC 6455 WebSockets, DNS (`AAAA` + TCP fallback), Wayland `AF_UNIX`/`SCM_RIGHTS` client, Linux PTY driver, and kernel IPC.

### Simplified 14-Tool Toolchain
- Unified developer binaries in `bin/`: `fondi`, `fondic`, `fondi-pkg`, `fondi-fmt`, `fondi-doc`, `fondi-lsp`, `fondi-dbg`, `fondi-repl`, `fondi-inspect`, `fondi-build`, `fondi-test`, `fondi-convert`, `fondi-migrate`, and `fondi-os`.
- Deterministic lockfile (`fondi.lock`) verification, Ed25519 `.fpkg` package signing/packing (`FDPK\x01`), staging-before-verify extraction, and VS Code extension (`dist/fondi-language-0.0.1.vsix`).
