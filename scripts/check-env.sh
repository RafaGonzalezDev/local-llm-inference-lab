#!/usr/bin/env bash
set -Eeuo pipefail

ENV_FILE="${1:-${ENV_FILE:-.env}}"

info() { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
error() { printf '[ERROR] %s\n' "$*" >&2; }

load_env() {
  if [[ -f "${ENV_FILE}" ]]; then
    info "Loading ${ENV_FILE}"
    set +u
    set -a
    # shellcheck disable=SC1090
    source "${ENV_FILE}"
    set +a
    set -u
  else
    warn "Environment file not found: ${ENV_FILE}. Falling back to current environment."
  fi
}

is_integer() {
  [[ "$1" =~ ^[0-9]+$ ]]
}

check_required_var() {
  local name="$1"
  local value="${!name:-}"

  if [[ -z "${value}" ]]; then
    error "Missing required variable: ${name}"
    return 1
  fi

  return 0
}

check_integer_var() {
  local name="$1"
  local value="${!name:-}"

  if [[ -n "${value}" ]] && ! is_integer "${value}"; then
    error "${name} must be an integer. Current value: ${value}"
    return 1
  fi

  return 0
}

main() {
  local failed=0

  load_env

  check_required_var LLAMA_SERVER_BIN || failed=1
  check_required_var MODEL_PATH || failed=1

  if [[ -n "${LLAMA_SERVER_BIN:-}" && ! -x "${LLAMA_SERVER_BIN}" ]]; then
    error "LLAMA_SERVER_BIN is not executable: ${LLAMA_SERVER_BIN}"
    failed=1
  fi

  if [[ -n "${MODEL_PATH:-}" && ! -f "${MODEL_PATH}" ]]; then
    error "MODEL_PATH does not point to a file: ${MODEL_PATH}"
    failed=1
  fi

  for name in PORT CTX_SIZE GPU_LAYERS CPU_MOE THREADS BATCH_SIZE UBATCH_SIZE; do
    check_integer_var "${name}" || failed=1
  done

  if [[ "${HOST:-127.0.0.1}" == "0.0.0.0" ]]; then
    warn "HOST=0.0.0.0 exposes the server on all interfaces. Use only on trusted networks."
  fi

  if [[ "${PORT:-8081}" == "8080" ]]; then
    warn "PORT=8080 is common for other local services. Consider 8081 to avoid collisions."
  fi

  if command -v ss >/dev/null 2>&1 && ss -lnt 2>/dev/null | grep -q ":${PORT:-8081} "; then
    warn "Port ${PORT:-8081} appears to be in use."
  fi

  if [[ "${failed}" -eq 1 ]]; then
    error "Environment validation failed."
    exit 1
  fi

  info "Environment looks usable."
}

main "$@"
