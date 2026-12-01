# Fondi Standard Library Reference

Fondi 0.0.01 organizes its standard library around a **3-Tier Architecture (`utso/`)** for `.fd` programs alongside the **freestanding systems layer (`utso/`)** used by the compiler, tools, and low-level kernel/driver workloads. External community packages are installed outside the core repository using `fondi-pkg` (`fondi.toml` / `fondi.lock`).

---

## Tier 1: `utso/core/` (7 Modules — Zero Allocation)

| Module | Import Path | Purpose |
|---|---|---|
| `mod.fd` | `core/mod` | Core tier entry re-exports |
| `option.fd` | `core/option` | Explicit `IntOption`, `StrOption`, `PtrOption` algebraic option wrappers |
| `result.fd` | `core/result` | Typed `Result` success/error propagation helpers |
| `math.fd` | `core/math` | Checked arithmetic, bit ops, integer/float helpers |
| `slice.fd` | `core/slice` | Bounds-checked slice view over contiguous memory |
| `atomic.fd` | `core/atomic` | Lock-free atomic compare-exchange and fence primitives |
| `simd.fd` | `core/simd` | Vector lane helpers and data-parallel kernels |

## Tier 2: `utso/alloc/` (6 Modules — Deterministic Memory & Collections)

| Module | Import Path | Purpose |
|---|---|---|
| `mod.fd` | `alloc/mod` | Alloc tier entry re-exports |
| `zone.fd` | `alloc/zone` | Scoped `ZoneAllocator` with `mark`/`rewind` and `O(1)` exit reclamation |
| `pool.fd` | `alloc/pool` | Fixed-block object slab pool allocator |
| `string_sso.fd` | `alloc/string_sso` | 23-byte inline Small-String Optimization (`SsoString`) |
| `map_swiss.fd` | `alloc/map_swiss` | Open-addressed SwissTable hash map (`SwissMap`) |
| `table.fd` | `alloc/table` | Structure-of-Arrays columnar `TableI64` analytics table |

## Tier 3: `utso/std/` (19 Modules — Capability-Tagged OS & Crypto)

| Module | Import Path | Purpose |
|---|---|---|
| `mod.fd` | `std/mod` | Std tier entry re-exports |
| `io.fd`, `fs.fd`, `path.fd` | `std/io`, `std/fs`, `std/path` | Buffered console I/O, file operations, POSIX path normalization |
| `env.fd`, `time.fd` | `std/env`, `std/time` | Process environment variables, monotonic/wall clocks, `sleep_ms` |
| `net.fd`, `ring_io.fd` | `std/net`, `std/ring_io` | TCP/UDP/HTTP networking and Linux `io_uring` async ring primitives |
| `flow.fd` | `std/flow` | Structured concurrency (`FlowChan`, `FlowGroup`, `FlowPool`) |
| `blake3.fd`, `argon2id.fd`, `crypto.fd` | `std/blake3`, `std/argon2id`, `std/crypto` | Official 256-bit BLAKE3 hashing, Argon2id KDF, high-level crypto |
| `deflate.fd`, `json.fd`, `toml.fd` | `std/deflate`, `std/json`, `std/toml` | RFC 1951 DEFLATE compression, JSON & TOML parsers |
| `abi.fd`, `silicon.fd` | `std/abi`, `std/silicon` | External C ABI (`uses [Abi]`) and direct syscall wrappers (`uses [Silicon]`) |
| `testing.fd`, `bench.fd` | `std/testing`, `std/bench` | Unit test assertions and nanosecond benchmark harness helpers |

---

## Freestanding Systems Layer (`utso/`)

`utso/` provides the low-level building blocks imported by the self-hosted compiler and tools:

- **`utso/syscalls.fd`, `utso/memory.fd`, `utso/arena.fd`, `utso/io.fd`, `utso/string.fd`**: Raw Linux syscalls, `mmap` allocators, bump arenas, and string utilities.
- **`utso/core/`**: W^X signed code capsules (`kavach_capsule.fd`), ELF64 `.so` dynamic loader & System V C-ABI (`ffi_native.fd`, `c_abi_call.fd`), 2D `ARGB8888` rasterizer (`simd_raster.fd`), TrueType + OpenType shaper (`ttf.fd`, `shaper.fd`), PNG/DEFLATE (`png.fd`), Robin-Hood maps (`hashmap.fd`), futex concurrency (`sync.fd`), CRC-32 WAL KV DB (`db.fd`), and JSON/regex/fibers.
- **`utso/crypto/`**: SHA-256, SHA-512, AES-128/256-GCM, ChaCha20-Poly1305, X25519, Ed25519, NIST P-256/P-384 ECDSA, RSA-PSS, and X.509 certificate verification.
- **`utso/net/`**: RFC 1035 DNS (`dns_pure.fd`, `dns_client.fd`), RFC 8446 TLS 1.3 client & server (`tls13_server.fd`), HTTP/1.1 + HTTP/2 (`h2`/`h2c`), WebSockets (`ws_engine.fd`), epoll server, and VirtIO-Net driver (`virtio_net.fd`).
- **`utso/io/nvme_direct.fd`, `utso/os/`**: Direct PCIe NVMe controller primitives, `CLONE_VM` OS threads (`thread.fd`), and bare-metal OS helpers.
