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

  if ! command -v docker >/dev/null 2>&1; then
    error "docker is required for this helper."
    exit 1
  fi

  local host_port="${PORT:-8081}"
  local container_name="${OPENWEBUI_CONTAINER_NAME:-open-webui}"
  local openwebui_port="${OPENWEBUI_PORT:-3000}"
  local image="${OPENWEBUI_IMAGE:-ghcr.io/open-webui/open-webui:main}"
  local llm_base_url="${LLM_API_BASE_URL:-http://host.docker.internal:${host_port}/v1}"

  if docker ps --format '{{.Names}}' | grep -qx "${container_name}"; then
    warn "Container already running: ${container_name}"
    info "OpenWebUI URL: http://localhost:${openwebui_port}"
    exit 0
  fi

  if docker ps -a --format '{{.Names}}' | grep -qx "${container_name}"; then
    warn "Removing stopped container with the same name: ${container_name}"
    docker rm "${container_name}" >/dev/null
  fi

  local args=(
    docker run -d
    --name "${container_name}"
    --add-host=host.docker.internal:host-gateway
    -p "${openwebui_port}:8080"
    -e "OPENAI_API_BASE_URLS=${llm_base_url}"
    -e "OPENAI_API_KEYS=local"
    "${image}"
  )

  print_command "${args[@]}"

  if is_true "${DRY_RUN:-false}"; then
    info "DRY_RUN=true, not starting OpenWebUI."
    exit 0
  fi

  "${args[@]}"

  info "OpenWebUI URL: http://localhost:${openwebui_port}"
  info "LLM API base URL from container: ${llm_base_url}"
}

main "$@"
