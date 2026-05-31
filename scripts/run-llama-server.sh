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

require_var() {
  local name="$1"
  local value="${!name:-}"

  if [[ -z "${value}" ]]; then
    error "Missing required variable: ${name}"
    exit 1
  fi
}

is_true() {
  case "${1:-}" in
    true | TRUE | yes | YES | 1 | on | ON) return 0 ;;
    *) return 1 ;;
  esac
}

print_command() {
  printf '[INFO] Command:'
  printf ' %q' "$@"
  printf '\n'
}

main() {
  load_env

  require_var LLAMA_SERVER_BIN
  require_var MODEL_PATH

  local dry_run="${DRY_RUN:-false}"

  if [[ ! -x "${LLAMA_SERVER_BIN}" ]]; then
    if is_true "${dry_run}"; then
      warn "LLAMA_SERVER_BIN is not executable, but continuing because DRY_RUN=true: ${LLAMA_SERVER_BIN}"
    else
      error "LLAMA_SERVER_BIN is not executable: ${LLAMA_SERVER_BIN}"
      exit 1
    fi
  fi

  if [[ ! -f "${MODEL_PATH}" ]]; then
    if is_true "${dry_run}"; then
      warn "MODEL_PATH does not point to a file, but continuing because DRY_RUN=true: ${MODEL_PATH}"
    else
      error "MODEL_PATH does not point to a file: ${MODEL_PATH}"
      exit 1
    fi
  fi

  local host="${HOST:-127.0.0.1}"
  local port="${PORT:-8081}"
  local ctx_size="${CTX_SIZE:-32768}"
  local batch_size="${BATCH_SIZE:-2048}"
  local ubatch_size="${UBATCH_SIZE:-512}"
  local threads="${THREADS:-8}"

  local args=(
    "${LLAMA_SERVER_BIN}"
    --model "${MODEL_PATH}"
    --host "${host}"
    --port "${port}"
    -c "${ctx_size}"
    -b "${batch_size}"
    -ub "${ubatch_size}"
    --threads "${threads}"
  )

  if [[ -n "${GPU_LAYERS:-}" ]]; then
    args+=(--n-gpu-layers "${GPU_LAYERS}")
  fi

  if [[ -n "${CPU_MOE:-}" && "${CPU_MOE}" != "0" ]]; then
    args+=(--n-cpu-moe "${CPU_MOE}")
  fi

  if [[ -n "${CACHE_TYPE_K:-}" ]]; then
    args+=(--cache-type-k "${CACHE_TYPE_K}")
  fi

  if [[ -n "${CACHE_TYPE_V:-}" ]]; then
    args+=(--cache-type-v "${CACHE_TYPE_V}")
  fi

  if is_true "${NO_MMAP:-false}"; then
    args+=(--no-mmap)
  fi

  if is_true "${MLOCK:-false}"; then
    args+=(--mlock)
  fi

  if [[ -n "${FLASH_ATTENTION:-}" && "${FLASH_ATTENTION}" != "off" ]]; then
    args+=(-fa "${FLASH_ATTENTION}")
  fi

  if is_true "${SPECIAL:-false}"; then
    args+=(--special)
  fi

  if [[ "${host}" == "0.0.0.0" ]]; then
    warn "Serving on all interfaces. Confirm that your network is trusted."
  fi

  print_command "${args[@]}"

  if is_true "${dry_run}"; then
    info "DRY_RUN=true, not starting server."
    exit 0
  fi

  exec "${args[@]}"
}

main "$@"
