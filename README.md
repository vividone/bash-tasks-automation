# Tasks Automation Using Bash Scripting

Production-style Linux automation scripts demonstrating idempotent filesystem provisioning, threshold-based system health monitoring, modular function libraries, and defensive Bash programming on **Ubuntu 26.04.1 LTS** (`volaitan`).

---

## Repository Structure
- `README.md` — Architectural explanations, script breakdowns, visual verification evidence, and completion checklist.
- `lib/utils.sh` — Reusable Bash function library (`log_msg`, `validate_safe_path`, `ensure_dir`) demonstrating `local` scoping and positional parameters.
- `scripts/01_dir_file_setup.sh` — Idempotent directory hierarchy and dynamic timestamped file generator.
- `scripts/02_system_health_monitor.sh` — Automated disk, memory, and process monitor using numeric thresholds and exit codes.
- `scripts/03_modular_safe_ops.sh` — Defensive orchestrator sourcing `lib/utils.sh` with `set -euo pipefail`, strict input validation, and `trap` signal cleanup.
- `artifacts/` — Generated workspace directories, configuration files, and timestamped audit logs.
- `screenshots/` — Visual terminal evidence verifying idempotency, exit code transitions, branch isolation, and input validation.

---

## 1. Idempotent Directory & File Automation (`scripts/01_dir_file_setup.sh`)
* **Core Concept — Idempotency:** In DevOps and CI/CD pipelines, automation scripts are frequently re-run after partial failures or configuration updates. An idempotent script produces the exact same end state whether executed once or ten times without throwing "File exists" errors or overwriting existing configurations.
* **Implementation Details:**
  * Uses `mkdir -p` paired with conditional file/directory tests (`[[ ! -d "$FULL_PATH" ]]` and `[[ ! -f "$CONFIG_FILE" ]]`) so existing directories and `app.conf` settings are preserved (`[SKIPPED]`) on subsequent runs.
  * Uses command substitution (`TIMESTAMP=$(date +"%Y%m%d_%H%M%S")`) to generate unique audit log filenames (`provision_<timestamp>.log`) per execution without colliding with historical logs.

![Idempotent Setup and Active Feature Branch](screenshots/01-idempotent-setup-and-branch.png)

---

## 2. System Health Monitoring & Exit Codes (`scripts/02_system_health_monitor.sh`)
* **Core Concept — Exit Codes (`$?`) as Automation Contracts:** Linux orchestration tools (cron, systemd, Jenkins, GitHub Actions) rely on process exit codes rather than human-readable text to determine success (`0`) or failure (`1`–`255`).
* **Implementation Details:**
  * Captures real-time telemetry into variables via `df -P /` (disk percentage), `free -m` (RAM utilization percentage), and `ps` (active process count and top memory consumer).
  * Evaluates metrics against configurable numeric thresholds (`DISK_THRESHOLD`, `MEM_THRESHOLD`) using `if [[ ... -ge ... ]]` conditionals. If any threshold is breached, `EXIT_STATUS` is set to `1`, alerting upstream automation pipelines.

![System Health Monitor Exit Codes](screenshots/02-health-monitor-exit-codes.png)

---

## 3. Modular Functions & Defensive Scripting (`lib/utils.sh` & `scripts/03_modular_safe_ops.sh`)
* **Core Concept — Modularity & Variable Scoping:** Encapsulating repetitive logic into named functions inside `lib/utils.sh` (imported via `source`) eliminates code duplication. Declaring variables with `local` restricts their scope to the function body, preventing accidental mutation of global state.
* **Core Concept — Defensive Programming & Signal Trapping:**
  * **`set -euo pipefail`:** Immediately exits if any command fails (`-e`), treats unset variables as errors (`-u`), and ensures pipeline failures propagate rather than being masked by the final command (`-o pipefail`).
  * **Input Validation:** Verifies argument count (`$#`), blocks dangerous root paths (`/`, `/etc`, `/usr`, `/var`) via `validate_safe_path`, and enforces positive integer checks via regex (`^[1-9][0-9]*$`).
  * **`trap cleanup EXIT INT TERM`:** Registers a cleanup handler that automatically deletes temporary lock files (`/tmp/ops_automation_$$.lock`) whether the script finishes normally, fails validation, or is interrupted via `Ctrl+C` (`SIGINT`).

![Modular Input Validation and Trap Cleanup](screenshots/03-modular-validation-and-trap.png)

---

## Completion Checklist
- [x] **Task 1 — Automate Directory and File Creation:** Implemented idempotent provisioning (`mkdir -p`, `touch`, `echo`), conditional existence checks, and dynamic timestamps in `scripts/01_dir_file_setup.sh`.
- [x] **Task 2 — Build a System Health Monitor:** Captured `df`, `free`, and `ps` metrics into variables, compared against thresholds, and returned accurate exit codes (`0` vs `1`) in `scripts/02_system_health_monitor.sh`.
- [x] **Task 3 — Refactor Using Functions:** Extracted `log_msg`, `validate_safe_path`, and `ensure_dir` into `lib/utils.sh` using positional arguments (`$1`, `$2`) and `local` variables, sourced cleanly by `scripts/03_modular_safe_ops.sh`.
- [x] **Task 4 — Implement Input Validation and Safety:** Enforced `set -euo pipefail`, validated paths and numeric inputs, and implemented `trap cleanup EXIT INT TERM` for lock-file hygiene.
- [x] **Task 5 — Document and Organize:** Structured repository into `scripts/`, `lib/`, `artifacts/`, and `screenshots/` with comprehensive architectural documentation and visual verification.
