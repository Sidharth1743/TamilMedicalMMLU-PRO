#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL_ID="${MODEL_ID:-gemma-4-e2b}"
SERVED_MODEL_NAME="${SERVED_MODEL_NAME:-gemma-4-e2b}"
HOST="${HOST:-127.0.0.1}"
PORT="${PORT:-8001}"
MAX_MODEL_LEN="${MAX_MODEL_LEN:-8192}"
GPU_MEMORY_UTILIZATION="${GPU_MEMORY_UTILIZATION:-0.90}"
MAX_NUM_SEQS="${MAX_NUM_SEQS:-64}"
MAX_NUM_BATCHED_TOKENS="${MAX_NUM_BATCHED_TOKENS:-32768}"

cd "$ROOT"

uv run --extra vllm vllm serve "$MODEL_ID"   --served-model-name "$SERVED_MODEL_NAME"   --host "$HOST"   --port "$PORT"   --trust-remote-code   --dtype bfloat16   --max-model-len "$MAX_MODEL_LEN"   --gpu-memory-utilization "$GPU_MEMORY_UTILIZATION"   --max-num-seqs "$MAX_NUM_SEQS"   --max-num-batched-tokens "$MAX_NUM_BATCHED_TOKENS"   --enable-chunked-prefill   --generation-config vllm
