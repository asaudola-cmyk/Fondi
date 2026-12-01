# Fondi 0.0.01 Production & Release Guide

Fondi 0.0.01 is a self-hosted, statically compiled bilingual (English & Bengali) systems programming language targeting Linux ELF64 (`x86_64`, `aarch64`, `riscv64`), Windows PE32+, macOS Mach-O (`arm64`), and WebAssembly/WASI with zero external C/libc/LLVM/Python dependencies.

## 1. Repository Architecture & Lean Core Boundary

- **Compiler (`src/compiler/` -> `bin/fondic`)**: Freestanding Stage-3 self-hosted compiler supporting `-O2`, Chaitin-Briggs graph-coloring register allocation, bounded E-Graph optimizations, `--strict-types`, `--strict-ownership`, `--kavach`, and `--prove`.
- **Lean Core Standard Library (`utso/` — 32 strict `.fd` modules)**:
  - `utso/core/` (`option`, `result`, `slice`, `mem`, `math`, `cmp`, `ops`, `atomic`, `fmt`, `panic`, `hash`, `convert`)
  - `utso/alloc/` (`box`, `vec`, `string`, `map`, `sync`)
  - `utso/std/` (`io`, `fs`, `net`, `process`, `env`, `time`, `sync`, `path`, `crypto`)
- **Extended / Legacy Compatibility Modules (`utso/` — 188 modules)**: Full-battery modules (`http`, `tls`, `x509`, `sql`, `wasm`, `ui`, `os`, `silicon`) available directly today and structured for gradual extraction into standalone `fondi-pkg` packages.
- **Native Toolchain (`src/tools/`)**: `fondi`, `fondi-pkg`, `fondi-build`, `fondi-inspect`, `fondi-convert`, `fondi-migrate`, `fondi-os`, `fondi-dbg`, `fondi-doc`, `fondi-fmt`, `fondi-lsp`, `fondi-repl`, `fondi-test`.

## 2. Pre-Release Deterministic Verification

Run the complete local verification suite before cutting a release:

```sh
# 1. Rebuild compiler and verify byte-identical Stage-2 / Stage-3 -O2 parity
./bin/fondic src/compiler/driver_cli.fd -O2 -o /tmp/s2
/tmp/s2 src/compiler/driver_cli.fd -O2 -o /tmp/s3
cmp /tmp/s2 /tmp/s3

# 2. Rebuild all 18 targets at -O2 and verify Static-PIE (ET_DYN, 0 RWE)
./bin/fondi-build
./scripts/verify_toolchain.sh

# 3. Verify all 221 regression suites and root lockfile
./bin/fondi test
./bin/fondi-pkg verify-lock fondi.lock

# 4. Build release bundles (Linux tarball, Windows PE32+ zip, VSIX, Unikernel)
make release
sha256sum dist/fondi-0.0.01-linux-x86_64.tar.gz \
          dist/fondi-0.0.01-windows-x86_64.zip \
          dist/fondi-language-0.0.1.vsix \
          dist/fondi_kernel.bin > dist/SHA256SUMS.txt
```

## 3. Publishing to GitHub & VS Code Marketplace

1. Rename/create the GitHub repository to `https://github.com/asaudola-cmyk/Fondi` and point your local `origin` remote to it:

```sh
git remote set-url origin https://github.com/asaudola-cmyk/Fondi.git
git push -u origin main
```

2. Tag and push the release to trigger [fondi-ci.yml](.github/workflows/fondi-ci.yml) across Ubuntu, Windows (`windows-latest`), and macOS (`macos-latest`):

```sh
git tag -a v0.0.01 -m "Fondi 0.0.01"
git push origin v0.0.01
```

3. Upload `dist/fondi-0.0.01-linux-x86_64.tar.gz`, `dist/fondi-0.0.01-windows-x86_64.zip`, `dist/fondi-language-0.0.1.vsix`, `dist/fondi_kernel.bin`, and `dist/SHA256SUMS.txt` to GitHub Releases.
4. Optionally publish the editor extension from `dist/fondi-language-0.0.1.vsix` via VS Code (`vsce publish --packagePath dist/fondi-language-0.0.1.vsix`) or Open VSX (`ovsx publish dist/fondi-language-0.0.1.vsix`).
