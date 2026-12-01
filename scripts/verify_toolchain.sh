#!/bin/sh
# POSIX toolchain verification harness for Fondi 0.0.01 (Unified utso/ Core)
set -e

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "[verify] Fondi 0.0.01 compiler & toolchain smoke check"
./bin/fondic --version
./bin/fondi --version

echo "[verify] Checking examples with Kavach and refinement prover..."
./bin/fondi check examples/01_hello_bilingual.fd
./bin/fondi check examples/03_kavach_capabilities.fd
./bin/fondi prove examples/04_refinement_types_and_proof.fd

echo "[verify] Verifying root fondi.lock manifest..."
./bin/fondi-pkg verify-lock fondi.lock

echo "[verify] Running quick truth benchmark..."
./bin/fondi bench --quick

echo "[ok] Fondi 0.0.01 toolchain smoke verification passed."
