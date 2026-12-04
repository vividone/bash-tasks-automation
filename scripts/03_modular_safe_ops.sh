#!/usr/bin/env bash
# ==============================================================================
# Script: 03_modular_safe_ops.sh
# Purpose: Demonstrates modular function sourcing, input validation, and trap cleanup.
# Usage:   ./scripts/03_modular_safe_ops.sh <workspace_dir> <retention_days>
# ==============================================================================

set -euo pipefail

# Resolve script directory dynamically so sourcing works from any working directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/utils.sh"

TEMP_LOCK_FILE="/tmp/ops_automation_$$.lock"

# Trap handler: guarantees temporary lock cleanup on EXIT, INT (Ctrl+C), or TERM
cleanup() {
    local exit_code=$?
    if [[ -f "$TEMP_LOCK_FILE" ]]; then
        rm -f "$TEMP_LOCK_FILE"
        log_msg "CLEANUP" "Trap removed temporary lock file: $TEMP_LOCK_FILE"
    fi
    log_msg "FINAL" "Script terminated with exit code: $exit_code"
}
trap cleanup EXIT INT TERM

# Input Validation 1: Check argument count
if [[ $# -lt 2 ]]; then
    log_msg "ERROR" "Missing arguments. Usage: $0 <workspace_dir> <retention_days>"
    exit 1
fi

WORKSPACE_DIR="$1"
RETENTION_DAYS="$2"

# Input Validation 2: Validate path safety via sourced library function
validate_safe_path "$WORKSPACE_DIR"

# Input Validation 3: Ensure retention_days is a positive integer
if ! [[ "$RETENTION_DAYS" =~ ^[1-9][0-9]*$ ]]; then
    log_msg "ERROR" "Retention days must be a positive integer. Received: $RETENTION_DAYS"
    exit 1
fi

# Create temporary lock file to demonstrate trap lifecycle
touch "$TEMP_LOCK_FILE"
log_msg "LOCK" "Acquired lock file: $TEMP_LOCK_FILE"

# Execute modular provisioning tasks
ensure_dir "$WORKSPACE_DIR"
ensure_dir "$WORKSPACE_DIR/reports"
ensure_dir "$WORKSPACE_DIR/archives"

REPORT_FILE="$WORKSPACE_DIR/reports/audit_$(date +%Y%m%d).txt"
echo "Validated workspace=$WORKSPACE_DIR | Retention=${RETENTION_DAYS}d" > "$REPORT_FILE"
log_msg "SUCCESS" "Generated validated report: $REPORT_FILE"
