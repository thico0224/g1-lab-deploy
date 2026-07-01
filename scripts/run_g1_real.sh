#!/usr/bin/env bash
set -euo pipefail

IFACE="${1:-}"
if [[ -z "$IFACE" ]]; then
  echo "Usage: $0 <ethernet-interface>" >&2
  echo "Example: $0 eno1" >&2
  exit 2
fi

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT/deploy/robots/g1_29dof/build"
exec ./g1_ctrl --network "$IFACE"
