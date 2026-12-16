
#!/usr/bin/env bash

set -euo pipefail

# Convert username to lowercase
LOWERCASE_USERNAME=$(echo "$ZOWE_USERNAME" | tr '[:upper:]' '[:lower:]')

TARGET_DIR="/z/${LOWERCASE_USERNAME}/cobolcheck"

echo "Target directory: $TARGET_DIR"

# Check if directory exists
if ! zowe zos-files list uss-files "$TARGET_DIR" >/dev/null 2>&1; then
    echo "Directory does not exist. Creating it..."
    zowe zos-files create uss-directory "$TARGET_DIR"
else
    echo "Directory already exists."
fi

# Upload COBOL Check directory
echo "Uploading COBOL Check files..."

zowe zos-files upload dir-to-uss \
    "./cobol-check" \
    "$TARGET_DIR" \
    --recursive

# Upload JAR separately in binary mode
echo "Uploading COBOL Check JAR..."

zowe zos-files upload file-to-uss \
    "./cobol-check-0.2.9.jar" \
    "$TARGET_DIR/cobol-check-0.2.9.jar" \
    --binary

# Verify upload
echo "Verifying upload..."
zowe zos-files list uss-files "$TARGET_DIR"

echo "Upload completed successfully."
