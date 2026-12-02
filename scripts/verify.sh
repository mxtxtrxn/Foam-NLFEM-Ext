#!/usr/bin/env sh
# Full local verification pipeline. POSIX sh; the target is Linux.
# Usage: sh scripts/verify.sh
set -eu

BUILD_DIR="${BUILD_DIR:-build}"
JOBS="${JOBS:-4}"

cmake -S . -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release
cmake --build "$BUILD_DIR" -j "$JOBS"

( cd "$BUILD_DIR" && ctest --output-on-failure )

mkdir -p results
(
  cd "$BUILD_DIR"
  ./apps/single_element_test | tee ../results/single_element.log
  ./apps/mesh_compression_test | tee ../results/mesh_compression.log
  ./apps/snap_through_demo | tee ../results/snap_through.log
  cp -f foam_*_curve.csv ../results/ 2>/dev/null || true
)

printf 'Verification finished. Logs and curves are in results/.\n'
