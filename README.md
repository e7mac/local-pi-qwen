# Local Pi + Qwen Setup

Run the [`pi` coding agent](https://www.npmjs.com/package/@earendil-works/pi-coding-agent)
against a **local Qwen3.6-35B-A3B** model served by `llama.cpp` — fully offline, $0 per
call. Tested on an Apple Silicon Mac (M5 Pro, 48 GB).

## Start the model server (macOS)

```sh
./start-qwen.sh
```

Loads the GGUF from the local Hugging Face cache by path, so startup needs no network.
Defaults to `unsloth/Qwen3.6-35B-A3B-GGUF` **UD-Q6_K** (~27 GB) with `--flash-attn on`
(important for long-context / agentic sessions). Override with env vars:
`MODEL_PATH`, `MMPROJ_PATH`, `CTX_SIZE` (default 32768), `PORT` (8080), `ALIAS`.

If memory pressure gets high, drop the context:

```sh
CTX_SIZE=16384 ./start-qwen.sh
```

## Run Pi against it

On the host:

```sh
pi --provider llama-cpp --model qwen3.6-35b-a3b
```

Or inside the Docker sandbox (mounts the current project at `/workspace`):

```sh
./pi-sandbox.sh "$PWD"
```

## Run it as a LaunchAgent (keep the server up)

Copy `com.local.qwen-llama-server.plist.example` to
`~/Library/LaunchAgents/com.local.qwen-llama-server.plist`, edit the absolute paths
(launchd does not expand `$HOME`), then:

```sh
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.local.qwen-llama-server.plist
launchctl print     gui/$(id -u)/com.local.qwen-llama-server
launchctl kickstart -k gui/$(id -u)/com.local.qwen-llama-server   # restart
launchctl bootout   gui/$(id -u) ~/Library/LaunchAgents/com.local.qwen-llama-server.plist
```

## Notes

- **Quant:** Q6_K is the recommended tier for coding (6-bit; Unsloth Dynamic quants
  rank well on KL-divergence). 4-bit is fine for lighter use.
- **Why llama.cpp and not MLX:** for *agentic / tool-calling* use, llama.cpp is the
  better choice — MLX's speed edge is short-prompt-only, it's slower on long-context
  prefill (no Flash Attention), and `mlx_lm.server` has open tool-calling bugs for
  non-Coder Qwen3.x. MLX only wins for pure short-prompt chat throughput.
- **Pointing Pi at the server:** see `models.example.json` (OpenAI-compatible
  provider, `apiKey: "none"`). The sandbox reaches the host at `host.lima.internal`.

## Files

| File | Purpose |
|---|---|
| `start-qwen.sh` | Launch `llama-server` with the local GGUF |
| `pi-sandbox.sh` | Run `pi` in a Docker sandbox (colima) |
| `Dockerfile.pi` | Sandbox image for `pi` |
| `com.local.qwen-llama-server.plist.example` | LaunchAgent template (edit paths) |
| `models.example.json` | Example Pi provider config for the local server |

Runtime state (`.pi-agent-container/`, logs, pid) and model weights are gitignored.
