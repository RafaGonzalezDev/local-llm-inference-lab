# OpenWebUI

OpenWebUI can provide a local browser UI for the model served by `llama-server`.

## Recommended ports

| Service | Port |
|---|---:|
| `llama-server` | `8081` |
| OpenWebUI | `3000` |

This avoids the common collision where both services try to use `8080`.

## Start the model server

Configure `.env` first, then run:

```bash
./scripts/check-env.sh
./scripts/run-llama-server.sh
```

Validate the API:

```bash
./scripts/smoke-openai-api.sh
```

## Start OpenWebUI with Docker

```bash
./scripts/openwebui-docker.sh
```

Open:

```txt
http://localhost:3000
```

The helper configures OpenWebUI to reach the local server through:

```txt
http://host.docker.internal:8081/v1
```

On Linux, the script adds Docker's `host-gateway` mapping for `host.docker.internal`.

## Stop OpenWebUI

```bash
./scripts/openwebui-stop.sh
```

## Docker Compose alternative

```bash
docker compose -f compose.openwebui.example.yml up -d
```

Stop it with:

```bash
docker compose -f compose.openwebui.example.yml down
```

## Configurable variables

| Variable | Default |
|---|---|
| `OPENWEBUI_CONTAINER_NAME` | `open-webui` |
| `OPENWEBUI_PORT` | `3000` |
| `OPENWEBUI_IMAGE` | `ghcr.io/open-webui/open-webui:main` |
| `LLM_API_BASE_URL` | `http://host.docker.internal:8081/v1` |

Set these in `.env` if needed.

## Notes

- Keep the model server on `127.0.0.1` unless LAN access is explicitly needed.
- Do not paste private prompts, credentials, client data, or sensitive documents into public demos.
- OpenWebUI environment variables can change between releases. If the container does not detect the local server, verify the current OpenWebUI documentation.
