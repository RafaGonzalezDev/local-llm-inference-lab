# How it works

This repository wraps a local `llama.cpp`-compatible `llama-server` with reusable configuration files and small helper scripts.

## Runtime flow

```txt
profiles/*.example.env or .env
        |
        v
scripts/check-env.sh
        |
        v
scripts/run-llama-server.sh
        |
        v
llama-server
        |
        v
OpenAI-compatible local API
        |
        +--> scripts/smoke-openai-api.sh
        +--> OpenWebUI
        +--> local developer tools or coding agents
```

## Main pieces

### `profiles/`

Contains example environment files for different model sizes and tuning strategies. These files are templates. Copy one to `.env` and update local paths.

### `.env`

Your local configuration. It should contain the real path to your model and server binary.

This file is ignored by git.

### `scripts/run-llama-server.sh`

Reads `.env`, builds a `llama-server` command, prints it, and starts the server.

Use `DRY_RUN=true` to inspect the command without running it.

### `scripts/check-env.sh`

Checks that required variables exist, numeric values are valid, and the selected port is not obviously problematic.

### `scripts/smoke-openai-api.sh`

Calls the local OpenAI-compatible API to confirm the server is reachable.

### OpenWebUI helpers

`openwebui-docker.sh` starts OpenWebUI configured against the local model server. `openwebui-stop.sh` stops and removes that container.

## Recommended local layout

```txt
local-llm-inference-lab/
├── .env
├── models/
│   └── your-model.gguf
└── tools/
    └── llama.cpp/
        └── build/bin/llama-server
```

Both `models/` and `tools/` are ignored by git.

## Why profiles are `.env` files

Using environment files keeps scripts simple and makes it easy to switch between model sizes:

```bash
cp profiles/cpu-safe.example.env .env
cp profiles/qwen-9b.example.env .env
cp profiles/qwen-a3b-moe.example.env .env
```

After copying, edit `.env` with your real local paths.
