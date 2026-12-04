#!/usr/bin/env bash
# ==============================================================================
# Script: 02_system_health_monitor.sh
# Purpose: Evaluates disk, memory, and process health against thresholds using exit codes.
# ==============================================================================

set -euo pipefail

DISK_THRESHOLD="${1:-80}"
MEM_THRESHOLD="${2:-85}"
EXIT_STATUS=0

echo "=== System Health Assessment ($(date +"%Y-%m-%d %H:%M:%S")) ==="

# 1. Capture Root Disk Usage (%) via command substitution
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub(/%/, "", $5); print $5}')
echo "[METRIC] Root Disk Usage: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"

if [[ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]]; then
    echo "[ALERT] Disk usage exceeded threshold (${DISK_USAGE}% >= ${DISK_THRESHOLD}%)!"
    EXIT_STATUS=1
else
    echo "[PASS] Disk usage is within safe limits."
fi

# 2. Capture Memory Usage (%) via free -m
MEM_USAGE=$(free -m | awk '/^Mem:/ {printf "%.0f", ($3/$2)*100}')
echo "[METRIC] Memory Usage: ${MEM_USAGE}% (Threshold: ${MEM_THRESHOLD}%)"

if [[ "$MEM_USAGE" -ge "$MEM_THRESHOLD" ]]; then
    echo "[ALERT] Memory usage exceeded threshold (${MEM_USAGE}% >= ${MEM_THRESHOLD}%)!"
    EXIT_STATUS=1
else
    echo "[PASS] Memory usage is within safe limits."
fi

# 3. Capture Running Process Count & Top Consumer
PROC_COUNT=$(ps -e --no-headers | wc -l)
TOP_PROC=$(ps -eo comm,%mem --sort=-%mem | awk 'NR==2 {print $1 " (" $2 "%)"}')
echo "[METRIC] Active Processes: ${PROC_COUNT} | Top Memory Consumer: ${TOP_PROC}"

echo "[EXIT] Exiting with status code: $EXIT_STATUS"
exit "$EXIT_STATUS"
