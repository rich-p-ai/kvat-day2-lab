#!/bin/sh
# validate.sh
# Renders Kustomize packages and checks every YAML file with kubeconform.
# Does not contact a cluster.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Need $1 on PATH." >&2
    exit 1
  }
}

need kustomize
need kubeconform

SCHEMA_DEFAULT='default'
SCHEMA_CRD='https://raw.githubusercontent.com/datreeio/CRDs-catalog/main/{{.Group}}/{{.ResourceKind}}_{{.ResourceAPIVersion}}.json'

conform() {
  kubeconform -strict -summary \
    -schema-location "$SCHEMA_DEFAULT" \
    -schema-location "$SCHEMA_CRD" \
    "$@"
}

render() {
  dir="$1"
  echo "== kustomize build $dir =="
  rendered="$(kustomize build "$dir")"
  printf '%s\n' "$rendered" | conform
}

render_exercise_overlay() {
  src="$1"
  tmp="$(mktemp -d)"
  mkdir -p "$tmp/base" "$tmp/overlay"
  cp base/app.yaml base/kustomization.yaml "$tmp/base/"
  cp "$src" "$tmp/overlay/kustomization.yaml"
  echo "== kustomize build $src =="
  rendered="$(kustomize build "$tmp/overlay")"
  printf '%s\n' "$rendered" | conform
  rm -rf "$tmp"
}

render base
render overlay
render overlay-training-a
render argocd

echo "== baseline =="
conform baseline/*.yaml

echo "== exercise Service objects =="
conform exercises/service-wrong-port.yaml exercises/service-selector.yaml

render_exercise_overlay exercises/overlay-wrong-port.yaml
render_exercise_overlay exercises/overlay-service-selector.yaml
render_exercise_overlay exercises/overlay-missing-limits.yaml
render_exercise_overlay exercises/overlay-latest-tag.yaml

echo "validate.sh: all checks passed"
