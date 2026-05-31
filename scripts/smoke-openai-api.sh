#!/usr/bin/env bash
set -Eeuo pipefail

ENV_FILE="${1:-${ENV_FILE:-.env}}"

info() { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
error() { printf '[ERROR] %s\n' "$*" >&2; }

load_env() {
  if [[ -f "${ENV_FILE}" ]]; then
    set +u
    set -a
    # shellcheck disable=SC1090
    source "${ENV_FILE}"
    set +a
    set -u
  fi
}

print_json() {
  if command -v jq >/dev/null 2>&1; then
    jq .
  else
    cat
  fi
}

main() {
  load_env

  if ! command -v curl >/dev/null 2>&1; then
    error "curl is required."
    exit 1
  fi

  local host="${HOST:-127.0.0.1}"
  local port="${PORT:-8081}"
  local base_url="${BASE_URL:-http://${host}:${port}/v1}"
  local model="${TEST_MODEL:-local-model}"

  info "Checking ${base_url}/models"
  curl -fsS "${base_url}/models" | print_json

  info "Sending a minimal chat completion request"
  curl -fsS "${base_url}/chat/completions" \
    -H 'Content-Type: application/json' \
    -d "{\"model\":\"${model}\",\"messages\":[{\"role\":\"user\",\"content\":\"Reply with one short sentence.\"}],\"max_tokens\":32,\"temperature\":0.2}" | print_json
}

main "$@"
