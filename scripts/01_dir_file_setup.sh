#!/usr/bin/env bash
# ==============================================================================
# Script: 01_dir_file_setup.sh
# Purpose: Idempotently provisions a structured workspace with dynamic timestamps.
# ==============================================================================

set -euo pipefail

TARGET_ROOT="${1:-./artifacts/provisioned_workspace}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
SUBDIRS=("config" "logs" "backups" "data")

echo "[INFO] Initializing workspace at: $TARGET_ROOT"

# Idempotent check: safely create root directory only if absent
if [[ ! -d "$TARGET_ROOT" ]]; then
    mkdir -p "$TARGET_ROOT"
    echo "[CREATED] Root directory created: $TARGET_ROOT"
else
    echo "[SKIPPED] Root directory already exists: $TARGET_ROOT"
fi

# Provision nested subdirectories
for dir in "${SUBDIRS[@]}"; do
    FULL_PATH="$TARGET_ROOT/$dir"
    if [[ ! -d "$FULL_PATH" ]]; then
        mkdir -p "$FULL_PATH"
        echo "[CREATED] Subdirectory: $FULL_PATH"
    else
        echo "[OK] Subdirectory verified: $FULL_PATH"
    fi
done

# Create static config file only if missing (preserves existing edits)
CONFIG_FILE="$TARGET_ROOT/config/app.conf"
if [[ ! -f "$CONFIG_FILE" ]]; then
    touch "$CONFIG_FILE"
    echo "APP_ENV=production" > "$CONFIG_FILE"
    echo "LOG_LEVEL=INFO" >> "$CONFIG_FILE"
    echo "[CREATED] Baseline config: $CONFIG_FILE"
else
    echo "[SKIPPED] Config already exists (preserving content): $CONFIG_FILE"
fi

# Dynamic timestamped audit log (unique per execution)
AUDIT_LOG="$TARGET_ROOT/logs/provision_${TIMESTAMP}.log"
echo "Provisioning run completed at $TIMESTAMP by $USER" > "$AUDIT_LOG"
echo "[CREATED] Timestamped audit log: $AUDIT_LOG"
