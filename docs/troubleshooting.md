# Troubleshooting

## `LLAMA_SERVER_BIN is not executable`

Check that the binary exists and has execute permissions:

```bash
ls -l ./tools/llama.cpp/build/bin/llama-server
chmod +x ./tools/llama.cpp/build/bin/llama-server
```

Then update `.env`:

```env
LLAMA_SERVER_BIN=./tools/llama.cpp/build/bin/llama-server
```

## `MODEL_PATH does not point to a file`

Model files are intentionally not committed. Place a GGUF model locally:

```bash
mkdir -p models
mv ~/Downloads/your-model.gguf models/your-model.gguf
```

Then update `.env`:

```env
MODEL_PATH=./models/your-model.gguf
```

## Port already in use

Check listening ports:

```bash
ss -lntp
```

Use different ports for model serving and OpenWebUI:

```env
PORT=8081
OPENWEBUI_PORT=3000
```

## Out-of-memory or server crash

Try, in order:

1. Lower `CTX_SIZE`.
2. Lower `BATCH_SIZE` and `UBATCH_SIZE`.
3. Lower `GPU_LAYERS`.
4. Increase `CPU_MOE` for MoE models if supported.
5. Disable `MLOCK`.
6. Use a smaller model or a smaller quantization.

## Slow prompt processing

Try:

- increasing `BATCH_SIZE` if memory allows;
- enabling `FLASH_ATTENTION=on` if the build supports it;
- increasing GPU offload;
- using a smaller context window.

## OpenWebUI cannot reach the server

Verify the model server first:

```bash
./scripts/smoke-openai-api.sh
```

If OpenWebUI runs in Docker, ensure the base URL points to the host from inside the container:

```txt
http://host.docker.internal:8081/v1
```

## API smoke test fails

Check:

- server is running;
- `HOST` and `PORT` match;
- the endpoint exposes `/v1/models`;
- firewall rules are not blocking local requests.

## `DRY_RUN=true` still validates paths

`DRY_RUN=true` allows placeholder paths in `run-llama-server.sh` so you can inspect generated commands from example profiles.

For real execution, `LLAMA_SERVER_BIN` must be executable and `MODEL_PATH` must point to an existing GGUF file.
