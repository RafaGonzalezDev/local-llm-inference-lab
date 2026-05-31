#!/usr/bin/env bash
set -Eeuo pipefail

info() { printf '[INFO] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*" >&2; }
error() { printf '[ERROR] %s\n' "$*" >&2; }

failed=0

check_forbidden_files() {
  local matches
  matches=$(find . \
    -path './.git' -prune -o \
    \( -name '*.gguf' -o -name '*.ggml' -o -name '*.safetensors' -o -name '*.bin' -o -name '.env' -o -name '*.log' \) \
    -type f -print)

  if [[ -n "${matches}" ]]; then
    error "Forbidden local/model/runtime files found:"
    printf '%s\n' "${matches}" >&2
    failed=1
  fi
}

scan_patterns() {
  local rg_args=(
    --hidden
    --glob '!.git'
    --glob '!scripts/scan-safety.sh'
  )

  local patterns=(
    'BEGIN (RSA |OPENSSH |EC |DSA )?PRIVATE KEY'
    'sk-[A-Za-z0-9_-]{20,}'
    'ghp_[A-Za-z0-9_]{20,}'
    'xox[baprs]-[A-Za-z0-9-]{20,}'
    '(/home/[^/[:space:]]+|/Users/[^/[:space:]]+)'
  )

  if command -v rg >/dev/null 2>&1; then
    for pattern in "${patterns[@]}"; do
      if rg "${rg_args[@]}" -n "${pattern}" . >/tmp/local-llm-safety-scan.txt 2>/dev/null; then
        error "Sensitive-looking pattern found: ${pattern}"
        cat /tmp/local-llm-safety-scan.txt >&2
        failed=1
      fi
    done
  else
    warn "ripgrep not installed; skipping content pattern scan."
  fi
}

check_forbidden_files
scan_patterns

if [[ "${failed}" -eq 1 ]]; then
  error "Safety scan failed."
  exit 1
fi

info "Safety scan passed."
