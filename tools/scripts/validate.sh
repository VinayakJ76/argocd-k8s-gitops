#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
which kubeconform >/dev/null || { echo "Install kubeconform"; exit 1; }
which kube-linter >/dev/null || { echo "Install kube-linter"; exit 1; }
which conftest >/dev/null || { echo "Install conftest"; exit 1; }
which yamllint >/dev/null || { echo "Install yamllint (pip install yamllint)"; exit 1; }

"$ROOT/tools/scripts/render.sh"

kubeconform -strict -summary   -ignore-missing-schemas   -schema-location default   -schema-location 'https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{ .Group }}{{ if .Version }}/{{ .Version }}{{ end }}/{{ .ResourceKind }}.json'   "$ROOT/policies/conftest/testdata/dev.yaml" "$ROOT/policies/conftest/testdata/prod.yaml"

kube-linter lint "$ROOT/policies/conftest/testdata/dev.yaml" "$ROOT/policies/conftest/testdata/prod.yaml"

conftest test "$ROOT/policies/conftest/testdata/dev.yaml" "$ROOT/policies/conftest/testdata/prod.yaml" -p "$ROOT/policies/conftest/policies"

yamllint -s "$ROOT"
echo "[validate] all checks passed"
