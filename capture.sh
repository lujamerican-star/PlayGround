#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$PROJECT_DIR"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for screenshot output}"

if [[ ! "$CAPTURE_URL" =~ ^https?:// ]]; then
  echo 'CAPTURE_URL must be an absolute HTTP(S) URL.' >&2
  exit 1
fi
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"

# The runtime capture runner opens and closes its own browser, captures both
# requested viewports, and classifies navigation/browser timeouts as exit 75.
/usr/bin/time -p env CAPTURE_STRICT=1 node "$RUNTIME_DIR/scripts/default-capture.mjs"
