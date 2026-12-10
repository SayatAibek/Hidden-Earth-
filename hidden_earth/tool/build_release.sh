
#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Hidden Earth - Android Release"

if [[ ! -f android/key.properties ]]; then
  echo "ERROR: android/key.properties is missing."
  echo "Release signing must be configured first."
  exit 1
fi

if [[ ! -f local_config.json ]]; then
  echo "ERROR: local_config.json is missing."
  exit 1
fi

if git ls-files --error-unmatch android/key.properties \
    >/dev/null 2>&1; then
  echo "ERROR: Private signing settings are tracked by Git."
  exit 1
fi

python3 - <<'PY'
import json
from pathlib import Path

config = json.loads(
    Path("local_config.json").read_text()
)

if str(config.get("USE_FAKES", "false")).lower() != "false":
    raise SystemExit(
        "Set USE_FAKES to false in local_config.json."
    )

if not config.get("OPENTRIPMAP_API_KEY"):
    raise SystemExit(
        "Missing OPENTRIPMAP_API_KEY."
    )

print("Local configuration: OK")
PY

VERSION_LINE=$(
  grep -E '^version:[[:space:]]*[0-9]' pubspec.yaml |
  head -n 1
)

VERSION_RAW="${VERSION_LINE#version:}"
VERSION_RAW="$(echo "$VERSION_RAW" | xargs)"
VERSION="${VERSION_RAW%%+*}"

echo "Building Hidden Earth v${VERSION}"

mkdir -p "releases/v${VERSION}"
mkdir -p "release_symbols/v${VERSION}/real"
mkdir -p "release_symbols/v${VERSION}/fake"

flutter analyze
flutter test
bash tool/check_layers.sh

echo "Building real API release..."

flutter build apk \
  --release \
  --split-per-abi \
  --obfuscate \
  --split-debug-info="release_symbols/v${VERSION}/real" \
  --dart-define-from-file=local_config.json

cp \
  build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
  "releases/v${VERSION}/HiddenEarth-v${VERSION}-real-arm64.apk"

echo "Building offline demo release..."

flutter build apk \
  --release \
  --split-per-abi \
  --obfuscate \
  --split-debug-info="release_symbols/v${VERSION}/fake" \
  --dart-define=USE_FAKES=true

cp \
  build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
  "releases/v${VERSION}/HiddenEarth-v${VERSION}-fake-arm64.apk"

echo ""
echo "Release APKs:"
ls -lh "releases/v${VERSION}/"

echo ""
echo "Debug symbols:"
find "release_symbols/v${VERSION}" -type f

echo ""
echo "Build completed."
echo "Keep the signing key and symbols safely backed up."
