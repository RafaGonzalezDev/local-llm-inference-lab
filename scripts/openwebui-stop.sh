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

main() {
  load_env

  if ! command -v docker >/dev/null 2>&1; then
    error "docker is required for this helper."
    exit 1
  fi

  local container_name="${OPENWEBUI_CONTAINER_NAME:-open-webui}"

  if docker ps -a --format '{{.Names}}' | grep -qx "${container_name}"; then
    info "Stopping and removing ${container_name}"
    docker rm -f "${container_name}"
  else
    warn "Container not found: ${container_name}"
  fi
}

main "$@"
