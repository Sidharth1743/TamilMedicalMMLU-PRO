#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TASK="${TASK:-indic_mmlu_pro_tamil}"
MODEL_NAME="${MODEL_NAME:-gemma-4-e2b}"
TOKENIZER="${TOKENIZER:-google/gemma-4-E2B}"
BASE_URL="${BASE_URL:-http://127.0.0.1:8001/v1/completions}"
OUTPUT_DIR="${OUTPUT_DIR:-$ROOT/results/gemma4_e2b_vllm}"
NUM_CONCURRENT="${NUM_CONCURRENT:-32}"
BATCH_SIZE="${BATCH_SIZE:-8}"
MAX_LENGTH="${MAX_LENGTH:-8192}"
MAX_RETRIES="${MAX_RETRIES:-5}"

cd "$ROOT"

uv run lm_eval   --include_path "$ROOT/lm_eval/tasks"   --model local-completions   --model_args "model=$MODEL_NAME,base_url=$BASE_URL,tokenizer=$TOKENIZER,tokenizer_backend=huggingface,tokenized_requests=False,num_concurrent=$NUM_CONCURRENT,max_length=$MAX_LENGTH,max_retries=$MAX_RETRIES"   --tasks "$TASK"   --batch_size "$BATCH_SIZE"   --log_samples   --output_path "$OUTPUT_DIR"
