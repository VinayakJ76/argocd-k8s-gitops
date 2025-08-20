#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
echo "[render] dev overlay -> policies/conftest/testdata/dev.yaml"
kustomize build "$ROOT/apps/microservice/overlays/dev" > "$ROOT/policies/conftest/testdata/dev.yaml"
echo "[render] prod overlay -> policies/conftest/testdata/prod.yaml"
kustomize build "$ROOT/apps/microservice/overlays/prod" > "$ROOT/policies/conftest/testdata/prod.yaml"
echo "[render] done"
