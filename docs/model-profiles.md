# Model profiles

Profiles are reusable `.env` templates for common local inference setups. They are starting points, not universal recommendations.

Copy a profile to `.env`, update the paths, then tune the numeric values for your machine.

## Available profiles

| Profile | Use when |
|---|---|
| `cpu-safe.example.env` | You want a conservative baseline or are testing the setup for the first time |
| `qwen-9b.example.env` | You have a smaller/medium model and want a larger context window |
| `qwen-27b.example.env` | You are running a larger dense model and need explicit GPU layer tuning |
| `qwen-a3b-moe.example.env` | You are running a MoE-style model and want CPU MoE offload knobs |
| `nemotron.example.env` | You are experimenting with long-context MoE-style profiles |

## Recommended first run

```bash
cp profiles/cpu-safe.example.env .env
$EDITOR .env
./scripts/check-env.sh
DRY_RUN=true ./scripts/run-llama-server.sh
```

Once the baseline works, move to a profile closer to your model.

## Path variables

### `LLAMA_SERVER_BIN`

Path to your server binary.

Example when building inside this repo:

```env
LLAMA_SERVER_BIN=./tools/llama.cpp/build/bin/llama-server
```

Example external path:

```env
LLAMA_SERVER_BIN=/opt/llama.cpp/build/bin/llama-server
```

### `MODEL_PATH`

Path to your GGUF model.

Recommended repo-local path:

```env
MODEL_PATH=./models/your-model.gguf
```

External path example:

```env
MODEL_PATH=/mnt/models/your-model.gguf
```

## Serving variables

| Variable | Recommended starting point | Notes |
|---|---:|---|
| `HOST` | `127.0.0.1` | Use `0.0.0.0` only for trusted LAN access |
| `PORT` | `8081` | Keeps `8080` free for other tools |
| `THREADS` | CPU dependent | Start with physical cores or a conservative value |

## Context and batching

| Variable | Purpose | Tune when |
|---|---|---|
| `CTX_SIZE` | Maximum context window | Lower it if RAM/VRAM usage is too high |
| `BATCH_SIZE` | Prompt prefill batch size | Lower it if prefill crashes or memory spikes |
| `UBATCH_SIZE` | Micro-batch size | Lower it for tighter memory limits |

Suggested progression:

```txt
8192 -> 32768 -> 65536 -> 131072 -> 262144
```

Validate each step with realistic prompts before increasing context further.

## GPU and MoE tuning

| Variable | Purpose |
|---|---|
| `GPU_LAYERS` | Number of layers to offload to GPU |
| `CPU_MOE` | Number of MoE layers kept on CPU, if supported by your build |

Dense model workflow:

1. Start with a stable context size.
2. Increase `GPU_LAYERS` until VRAM pressure is too high.
3. Tune `BATCH_SIZE` and `UBATCH_SIZE` after generation is stable.

MoE model workflow:

1. Start with a conservative context size.
2. Increase `GPU_LAYERS` gradually.
3. Use `CPU_MOE` if your build supports it and VRAM is constrained.
4. Validate long prompts before assuming long-context stability.

## Optional flags

| Variable | Effect |
|---|---|
| `NO_MMAP=true` | Adds `--no-mmap` |
| `MLOCK=true` | Adds `--mlock` |
| `FLASH_ATTENTION=on` | Adds `-fa on` |
| `SPECIAL=true` | Adds `--special` |
| `DRY_RUN=true` | Prints the generated command without running it |

## Cache settings

Portable examples use:

```env
CACHE_TYPE_K=f16
CACHE_TYPE_V=f16
```

Some experimental builds may support custom cache types. Keep those values in your local `.env` unless the README clearly documents the required build.
