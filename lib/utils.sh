#!/usr/bin/env bash
# ==============================================================================
# Library: lib/utils.sh
# Purpose: Reusable logging, validation, and filesystem helper functions.
# ==============================================================================

log_msg() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] [$level] $message"
}

validate_safe_path() {
    local target_path="$1"

    # Reject empty input
    if [[ -z "$target_path" ]]; then
        log_msg "ERROR" "Target path cannot be empty."
        return 1
    fi

    # Reject critical system root paths to prevent accidental damage
    case "$target_path" in
        "/"|"/etc"|"/usr"|"/var"|"/bin"|"/boot"|"/home")
            log_msg "ERROR" "Unsafe system path rejected: $target_path"
            return 1
            ;;
    esac

    return 0
}

ensure_dir() {
    local dir_path="$1"
    if [[ ! -d "$dir_path" ]]; then
        mkdir -p "$dir_path"
        log_msg "CREATED" "Directory provisioned: $dir_path"
    else
        log_msg "OK" "Directory already exists: $dir_path"
    fi
}
