# Model profiles

Profiles are public-safe `.env` templates.

Copy one profile to `.env`, then edit local paths and tuning values:

```bash
cp profiles/cpu-safe.example.env .env
$EDITOR .env
```

## Profiles

- `cpu-safe.example.env` — conservative CPU-first baseline.
- `qwen-9b.example.env` — high-context 9B-style profile.
- `qwen-27b.example.env` — medium/large dense model profile.
- `qwen-a3b-moe.example.env` — MoE-style profile with CPU MoE offload.
- `nemotron.example.env` — long-context MoE-style profile.

## Required edits

At minimum, configure:

```env
LLAMA_SERVER_BIN=./tools/llama.cpp/build/bin/llama-server
MODEL_PATH=./models/your-model.gguf
```

Then validate:

```bash
./scripts/check-env.sh
DRY_RUN=true ./scripts/run-llama-server.sh
```
