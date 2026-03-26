#!/bin/bash
set -e

echo "=== Building Flutter Web (release) ==="
flutter build web --release

echo "=== Generating version.json ==="
BUILD_TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
BUILD_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")
cat > build/web/version.json << VEOF
{"version":"${BUILD_HASH}","buildTime":"${BUILD_TS}"}
VEOF
echo "Generated version.json: ${BUILD_HASH} @ ${BUILD_TS}"

echo "=== Build complete ==="
