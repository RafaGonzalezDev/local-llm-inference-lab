# Local LLM Inference Lab

A small, reproducible lab for running local GGUF models with a `llama.cpp`-compatible `llama-server` and exposing them through an OpenAI-compatible API.

The repository is designed to be useful as a practical reference: clone it, place a model locally, choose a profile, run the server, and connect local tools or OpenWebUI.

## What is included

```txt
.
├── .env.example                       # Reference local configuration
├── compose.openwebui.example.yml      # Optional OpenWebUI Docker Compose file
├── docs/
│   ├── how-it-works.md                # Repository flow and script responsibilities
│   ├── model-profiles.md              # Profile selection and tuning guide
│   ├── openwebui.md                   # OpenWebUI setup details
│   └── troubleshooting.md             # Common issues and fixes
├── profiles/
│   ├── cpu-safe.example.env           # Conservative CPU-first baseline
│   ├── nemotron.example.env           # Long-context MoE-style profile
│   ├── qwen-27b.example.env           # Medium/large dense model profile
│   ├── qwen-9b.example.env            # High-context 9B-style profile
│   └── qwen-a3b-moe.example.env       # MoE-style profile with CPU MoE offload
└── scripts/
    ├── check-env.sh                   # Validate local configuration
    ├── openwebui-docker.sh            # Start OpenWebUI with Docker
    ├── openwebui-stop.sh              # Stop OpenWebUI container
    ├── run-llama-server.sh            # Build and run the llama-server command
    ├── scan-safety.sh                 # Check for accidental local/private files
    └── smoke-openai-api.sh            # Test the OpenAI-compatible API
```

## Requirements

Required:

- Bash.
- `curl`.
- A `llama.cpp`-compatible `llama-server` binary.
- A local GGUF model file.

Optional:

- Docker, if you want to run OpenWebUI.
- `jq`, for formatted JSON in smoke tests.
- `make`, for convenience checks.
- `ripgrep`, for stronger safety scanning.

## 1. Get a `llama-server` binary

You can use any compatible `llama-server` binary. One common approach is to build `llama.cpp` locally.

Example:

```bash
mkdir -p tools
git clone https://github.com/ggml-org/llama.cpp tools/llama.cpp
cmake -S tools/llama.cpp -B tools/llama.cpp/build -DGGML_CUDA=ON
cmake --build tools/llama.cpp/build --config Release -j
```

If you do not use CUDA, adjust the build flags according to your platform and the official `llama.cpp` documentation.

After building, the binary is commonly available at:

```txt
./tools/llama.cpp/build/bin/llama-server
```

`tools/` is ignored by git, so local builds will not be committed.

## 2. Store a model locally

Model files are not part of this repository. Download a GGUF model separately and place it somewhere local.

Recommended local layout:

```bash
mkdir -p models
mv ~/Downloads/your-model.gguf models/your-model.gguf
```

Then your model path will be:

```txt
./models/your-model.gguf
```

The `models/` directory and common model file extensions are ignored by git.

You can also keep models outside the repository, for example:

```txt
/mnt/models/your-model.gguf
```

In that case, set `MODEL_PATH` to the external path in your `.env` file.

## 3. Choose and configure a profile

Profiles are environment files with reusable settings for different model sizes and hardware constraints.

Start with the safe baseline:

```bash
cp profiles/cpu-safe.example.env .env
```

Edit `.env`:

```bash
$EDITOR .env
```

Minimal example:

```env
LLAMA_SERVER_BIN=./tools/llama.cpp/build/bin/llama-server
MODEL_PATH=./models/your-model.gguf

HOST=127.0.0.1
PORT=8081

CTX_SIZE=8192
GPU_LAYERS=0
THREADS=8
BATCH_SIZE=512
UBATCH_SIZE=128
```

For larger models, copy one of these instead:

```bash
cp profiles/qwen-9b.example.env .env
cp profiles/qwen-27b.example.env .env
cp profiles/qwen-a3b-moe.example.env .env
cp profiles/nemotron.example.env .env
```

Then update at least:

- `LLAMA_SERVER_BIN`
- `MODEL_PATH`
- `GPU_LAYERS`
- `CTX_SIZE`
- `BATCH_SIZE`
- `UBATCH_SIZE`

See [`docs/model-profiles.md`](docs/model-profiles.md) for tuning guidance.

## 4. Validate the configuration

```bash
./scripts/check-env.sh
```

Preview the generated command without starting the server:

```bash
DRY_RUN=true ./scripts/run-llama-server.sh
```

You can also preview a profile directly:

```bash
DRY_RUN=true ./scripts/run-llama-server.sh profiles/qwen-9b.example.env
```

## 5. Start the model server

```bash
./scripts/run-llama-server.sh
```

By default, the server should be available at:

```txt
http://127.0.0.1:8081
```

Most `llama-server` builds expose OpenAI-compatible endpoints under `/v1`:

```txt
http://127.0.0.1:8081/v1/models
http://127.0.0.1:8081/v1/chat/completions
```

## 6. Test the API

In another terminal:

```bash
./scripts/smoke-openai-api.sh
```

Or manually:

```bash
curl http://127.0.0.1:8081/v1/models
```

## 7. Optional: run OpenWebUI

Start the model server first, then run:

```bash
./scripts/openwebui-docker.sh
```

Open:

```txt
http://localhost:3000
```

Stop OpenWebUI:

```bash
./scripts/openwebui-stop.sh
```

Docker Compose alternative:

```bash
docker compose -f compose.openwebui.example.yml up -d
```

See [`docs/openwebui.md`](docs/openwebui.md) for details.

## Configuration files

### `.env.example`

Reference file showing every supported variable. Copy values from it when creating your own `.env`.

### `.env`

Your local runtime configuration. This file is ignored by git and should contain real local paths.

### `profiles/*.example.env`

Reusable starting points for different model families or machine limits. Copy one to `.env`, then adjust local paths and tuning values.

### `compose.openwebui.example.yml`

Optional Docker Compose example for running OpenWebUI against the local model server.

## Main environment variables

| Variable | Description |
|---|---|
| `LLAMA_SERVER_BIN` | Path to your `llama-server` binary |
| `MODEL_PATH` | Path to your local GGUF model |
| `HOST` | Server host, usually `127.0.0.1` |
| `PORT` | Server port, recommended `8081` |
| `CTX_SIZE` | Context window size |
| `GPU_LAYERS` | Number of layers offloaded to GPU |
| `CPU_MOE` | Optional MoE CPU offload setting if supported |
| `THREADS` | CPU thread count |
| `BATCH_SIZE` | Prompt processing batch size |
| `UBATCH_SIZE` | Prompt processing micro-batch size |
| `CACHE_TYPE_K` | KV cache K type |
| `CACHE_TYPE_V` | KV cache V type |
| `NO_MMAP` | Add `--no-mmap` when `true` |
| `MLOCK` | Add `--mlock` when `true` |
| `FLASH_ATTENTION` | Flash attention setting, for example `on` or `off` |
| `SPECIAL` | Add `--special` when `true` |
| `DRY_RUN` | Print the command without starting the server |

## Useful commands

```bash
# Validate scripts and safety rules
make check

# Validate local env only
./scripts/check-env.sh

# Print generated server command
DRY_RUN=true ./scripts/run-llama-server.sh

# Start server
./scripts/run-llama-server.sh

# Smoke-test API
./scripts/smoke-openai-api.sh

# Start OpenWebUI
./scripts/openwebui-docker.sh
```

## Safety notes

- Do not commit `.env`.
- Do not commit model files.
- Do not commit logs, prompts, chat exports, or benchmark artifacts.
- Keep `HOST=127.0.0.1` unless you explicitly need LAN access.
- Use `HOST=0.0.0.0` only on trusted networks.

## More documentation

- [`docs/how-it-works.md`](docs/how-it-works.md)
- [`docs/model-profiles.md`](docs/model-profiles.md)
- [`docs/openwebui.md`](docs/openwebui.md)
- [`docs/troubleshooting.md`](docs/troubleshooting.md)

## License

MIT. See [`LICENSE`](LICENSE).
