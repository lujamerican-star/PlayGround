#!/usr/bin/env bash
set -euo pipefail

# Resolve the project from this script so the launcher works from any directory.
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$PROJECT_DIR"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must be set for deployment metadata}"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo 'PORT must be an integer from 1 to 65535.' >&2; exit 1; }

DIST_DIR="$PROJECT_DIR/dist"
DEPLOYMENT_FILE="$OPENCODE_WEB_DIR/deployment-output.json"

/usr/bin/time -p test -f "$PROJECT_DIR/public/index.html"
/usr/bin/time -p mkdir -p "$OPENCODE_WEB_DIR"
if [[ -f "$PROJECT_DIR/package.json" ]]; then
  /usr/bin/time -p npm install
else
  echo 'No package manifest; static project has no dependencies to install.'
fi
/usr/bin/time -p rm -rf "$DIST_DIR"
/usr/bin/time -p mkdir -p "$DIST_DIR"
/usr/bin/time -p cp -a "$PROJECT_DIR/public/." "$DIST_DIR/"
/usr/bin/time -p python3 -c 'import json,os,sys; json.dump({"project":sys.argv[1],"directory":sys.argv[2]}, open(sys.argv[3], "w"))' "$PROJECT_DIR" "$DIST_DIR" "$DEPLOYMENT_FILE"

# Keep the static server as the foreground process for the controller-owned session.
exec /usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIST_DIR"
