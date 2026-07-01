#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/deploy/robots/g1_29dof"
mkdir -p build
cd build
cmake ..
cmake --build . -j"$(nproc)"
