#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
umask 077

KEYSTORE="$HOME/hidden-earth-upload-keystore.jks"
PROPERTIES="android/key.properties"

echo "Hidden Earth - Android Signing Setup"

# Protect private signing files.
touch .gitignore

for pattern in "/android/key.properties" "*.jks" "*.keystore"; do
  if ! grep -Fxq "$pattern" .gitignore; then
    echo "$pattern" >> .gitignore
  fi
done

# Create the upload keystore once.
if [[ ! -f "$KEYSTORE" ]]; then
  if ! command -v keytool >/dev/null 2>&1; then
    echo "ERROR: keytool not found."
    echo "Run flutter doctor -v to locate Java."
    exit 1
  fi

  echo ""
  echo "Creating a new upload keystore."
  echo "Choose a strong password and keep it safe."
  echo "Use the SAME password for the key."
  echo ""

  keytool -genkeypair \
    -v \
    -keystore "$KEYSTORE" \
    -storetype JKS \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000 \
    -alias upload

else
  echo "Existing keystore found. It will not be overwritten."
fi

# Create the Gradle signing configuration.
if [[ ! -f "$PROPERTIES" ]]; then
  echo ""
  read -r -s -p "Enter your keystore password again: " PASSWORD
  echo ""

  if [[ -z "$PASSWORD" ]]; then
    echo "ERROR: Password cannot be empty."
    exit 1
  fi

  printf \
    'storePassword=%s\nkeyPassword=%s\nkeyAlias=upload\nstoreFile=%s\n' \
    "$PASSWORD" \
    "$PASSWORD" \
    "$KEYSTORE" \
    > "$PROPERTIES"

  unset PASSWORD

  chmod 600 "$PROPERTIES"
  echo "Created android/key.properties"
else
  echo "Existing key.properties found. Not overwritten."
fi

# Enable network access for the release APK.
python3 - <<'PY'
from pathlib import Path
import re

path = Path("android/app/src/main/AndroidManifest.xml")
content = path.read_text(encoding="utf-8")

permission = (
    '<uses-permission '
    'android:name="android.permission.INTERNET" />'
)

if permission not in content:
    content = content.replace(
        "<application",
        f"{permission}\n    <application",
        1,
    )

content = re.sub(
    r'android:label="[^"]*"',
    'android:label="Hidden Earth"',
    content,
    count=1,
)

path.write_text(content, encoding="utf-8")

print("Android app name: Hidden Earth")
print("Android internet permission: configured")
PY

echo ""
echo "Checking Git protection..."

git check-ignore android/key.properties || true

echo ""
echo "Android signing setup completed."
echo "Keep the keystore and passwords private."
