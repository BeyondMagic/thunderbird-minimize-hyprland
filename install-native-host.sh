#!/bin/bash

# Script to install native messaging host with correct path

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NATIVE_HOST_DIR="$HOME/.mozilla/native-messaging-hosts"
MANIFEST_FILE="$NATIVE_HOST_DIR/thunderbird_notify.json"

# Create native messaging hosts directory
mkdir -p "$NATIVE_HOST_DIR"

# Make the Python script executable
chmod +x "$SCRIPT_DIR/native-host/thunderbird_notify.py"

# Create manifest with correct absolute path
cat > "$MANIFEST_FILE" << EOF
{
  "name": "thunderbird_notify",
  "description": "Native messaging host for Thunderbird notifications",
  "path": "$SCRIPT_DIR/native-host/thunderbird_notify.py",
  "type": "stdio",
  "allowed_extensions": ["minimizeonclose@rsjtdrjgfuzkfg.com"]
}
EOF

echo "Native messaging host installed successfully!"
echo "Manifest file: $MANIFEST_FILE"
echo "Host script: $SCRIPT_DIR/native-host/thunderbird_notify.py"
