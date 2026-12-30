#!/bin/sh
# render.sh [overlay-dir]
# Prints the Kustomize render. Does not apply anything.
set -eu
DIR="${1:-overlay}"
if command -v kustomize >/dev/null 2>&1; then
  kustomize build "$DIR"
elif command -v kubectl >/dev/null 2>&1; then
  kubectl kustomize "$DIR"
else
  echo "Need kustomize or kubectl on PATH." >&2
  exit 1
fi
