#!/bin/bash
# ==============================================================================
# Fondi 0.0.01 Build Script (build.sh)
# Usage: ./build.sh [test|clean|install]
# ==============================================================================
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

mkdir -p bin dist

# 1. Bootstrap compiler if needed
if [ ! -x "bin/fondic" ]; then
    echo "[bootstrap] building Stage-3 Fondi compiler from seed..."
    chmod +x src/boot/fondi-seed 2>/dev/null || true
    if [ -f "src/boot/fondi-seed" ]; then
        src/boot/fondi-seed src/compiler/driver_cli.fd bin/fondic_stage1
        chmod +x bin/fondic_stage1
        ./bin/fondic_stage1 src/compiler/driver_cli.fd -O2 -o bin/fondic
        chmod +x bin/fondic
        rm -f bin/fondic_stage1
    elif [ -f "src/boot/fondi-seed.b64" ]; then
        (base64 -d src/boot/fondi-seed.b64 > bin/fondic_seed 2>/dev/null || \
         base64 --decode src/boot/fondi-seed.b64 > bin/fondic_seed 2>/dev/null || \
         base64 -D src/boot/fondi-seed.b64 > bin/fondic_seed 2>/dev/null)
        chmod +x bin/fondic_seed
        ./bin/fondic_seed src/compiler/driver_cli.fd -O2 -o bin/fondic
        chmod +x bin/fondic
        rm -f bin/fondic_seed
    fi
    echo "[ok] compiler bootstrapped: bin/fondic"
fi

# 2. Build core runner and CLI
if [ ! -x "bin/fondi" ]; then
    echo "[build] compiling bin/fondi..."
    ./bin/fondic src/tools/fondi.fd -O2 -o bin/fondi
    chmod +x bin/fondi
fi

if [ "$1" = "test" ]; then
    ./bin/fondi test
elif [ "$1" = "install" ]; then
    ./install.sh
elif [ "$1" = "clean" ]; then
    rm -rf bin/ dist/ build/ *.bin /tmp/fondi_tst_*
    echo "[clean] removed build artifacts."
else
    # Compile core toolchain
    [ -x "bin/fondi-pkg" ] || (./bin/fondic src/tools/fondi_pkg.fd -O2 -o bin/fondi-pkg && chmod +x bin/fondi-pkg)
    [ -x "bin/fondi-fmt" ] || (./bin/fondic src/tools/fondi_fmt.fd --kavach -O2 -o bin/fondi-fmt && chmod +x bin/fondi-fmt)
    [ -x "bin/fondi-doc" ] || (./bin/fondic src/tools/fondi_doc.fd --kavach -O2 -o bin/fondi-doc && chmod +x bin/fondi-doc)
    [ -x "bin/fondi-inspect" ] || (./bin/fondic src/tools/fondi_inspect.fd --kavach -O2 -o bin/fondi-inspect && chmod +x bin/fondi-inspect)
    [ -x "bin/fondi-lsp" ] || (./bin/fondic src/tools/fondi_lsp.fd -O2 -o bin/fondi-lsp && chmod +x bin/fondi-lsp)
    [ -x "bin/fondi-dbg" ] || (./bin/fondic src/tools/fondi_dbg.fd -O2 -o bin/fondi-dbg && chmod +x bin/fondi-dbg)
    [ -x "bin/fondi-repl" ] || (./bin/fondic src/tools/fondi_repl.fd -O2 -o bin/fondi-repl && chmod +x bin/fondi-repl)
    [ -x "bin/fondi-convert" ] || (./bin/fondic src/tools/fondi_convert.fd -O2 -o bin/fondi-convert && chmod +x bin/fondi-convert)
    [ -x "bin/fondi-migrate" ] || (./bin/fondic src/tools/fondi_migrate.fd -O2 -o bin/fondi-migrate && chmod +x bin/fondi-migrate)
    [ -x "bin/fondi-os" ] || (./bin/fondic src/tools/fondi_os.fd -O2 -o bin/fondi-os && chmod +x bin/fondi-os)
    [ -x "bin/fondi-build" ] || (./bin/fondic src/tools/fondi_build.fd -O2 -o bin/fondi-build && chmod +x bin/fondi-build)
    [ -x "bin/fondi-test" ] || (./bin/fondic tests/run_tests.fd -O2 -o bin/fondi-test && chmod +x bin/fondi-test)
    echo "Native Fondi 0.0.01 developer toolchain built in bin/"
fi
