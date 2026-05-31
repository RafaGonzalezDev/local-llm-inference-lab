# Scripts

Small helper scripts for local LLM serving.

## Scripts

- `check-env.sh` — validates required variables, file paths, numeric settings, and common port issues.
- `run-llama-server.sh` — builds and runs a `llama-server` command from `.env` or a profile file.
- `smoke-openai-api.sh` — checks `/v1/models` and sends a minimal chat completion request.
- `openwebui-docker.sh` — starts OpenWebUI in Docker against the local model server.
- `openwebui-stop.sh` — stops and removes the OpenWebUI container.
- `scan-safety.sh` — searches for model files, `.env`, logs, and sensitive-looking patterns.

## Common usage

```bash
./scripts/check-env.sh
DRY_RUN=true ./scripts/run-llama-server.sh
./scripts/run-llama-server.sh
./scripts/smoke-openai-api.sh
```

Pass a profile file explicitly:

```bash
DRY_RUN=true ./scripts/run-llama-server.sh profiles/qwen-9b.example.env
```
