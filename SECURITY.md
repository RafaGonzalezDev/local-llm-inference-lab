# Security and data safety

This repository is intended to be safe to share publicly. It should contain scripts, examples, and documentation only.

## Do not commit

- `.env` files with real local paths.
- GGUF model files or any model weights.
- API keys, tokens, credentials, SSH keys, or certificates.
- Prompt logs, chat exports, sessions, or user data.
- Client-specific screenshots, examples, or benchmark data.
- Generated artifacts, caches, or logs.

## Before sharing

Run:

```bash
make check
```

Then inspect the working tree:

```bash
git status --short
git diff --stat
```

## Local serving

Keep `HOST=127.0.0.1` by default. Use `HOST=0.0.0.0` only on a trusted network and only when you intentionally want LAN access.
