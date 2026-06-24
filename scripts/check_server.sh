#!/usr/bin/env bash
set -euo pipefail

MODEL_NAME="${MODEL_NAME:-gemma-4-e2b}"
BASE_URL="${BASE_URL:-http://127.0.0.1:8001/v1/completions}"

curl "$BASE_URL"   -H "Content-Type: application/json"   -d "{
    "model": "$MODEL_NAME",
    "prompt": "The capital of India is",
    "max_tokens": 8,
    "temperature": 0
  }"
