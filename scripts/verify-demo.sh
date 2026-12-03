#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_name="asdas2-demo-smoke-$$"
port="${DEMO_PORT:-18081}"

cleanup() {
  DEMO_PORT="$port" docker compose \
    -f "$repo_dir/compose.yaml" \
    -p "$project_name" \
    down --remove-orphans >/dev/null 2>&1 || true
}
trap cleanup EXIT

DEMO_PORT="$port" docker compose \
  -f "$repo_dir/compose.yaml" \
  -p "$project_name" \
  config >/dev/null

DEMO_PORT="$port" docker compose \
  -f "$repo_dir/compose.yaml" \
  -p "$project_name" \
  up -d --wait

body="$(curl -fsS "http://127.0.0.1:${port}/")"
grep -Fq "asdas2 GitOps Demo" <<<"$body"

echo "Smoke test passed"
