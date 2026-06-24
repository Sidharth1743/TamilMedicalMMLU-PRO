# TamilMedicalMMLU-PRO

A standalone, `uv`-managed runner for the **Tamil subset of IndicMMLU-Pro**, with
first-class support for the **Health (medical)** subject. It evaluates any model
served behind an OpenAI-compatible `/v1/completions` endpoint (for example,
[vLLM](https://docs.vllm.ai)) using
[lm-eval](https://github.com/EleutherAI/lm-evaluation-harness).

The repository is self-contained: a fresh clone can run the benchmark without any
external task checkout. It does **not** redistribute or modify the
`LinguaLift/IndicMMLU-Pro` dataset — only the lm-eval task configuration is
packaged here, and the dataset is loaded from Hugging Face at runtime.

## How It Works

The evaluation has two moving parts that run in separate terminals:

1. **A model server** exposes an OpenAI-compatible `/v1/completions` API
   (vLLM by default).
2. **lm-eval** sends multiple-choice loglikelihood requests to that server,
   scores them, and writes the results.

```
LinguaLift/IndicMMLU-Pro (tamil) ──▶ lm-eval ──HTTP──▶ /v1/completions (vLLM)
                                        │
                                        ▼
                                results/*.json + samples
```

## The Tasks

| Property | Value |
|---|---|
| Health-only task | `indic_mmlu_pro_tamil_health` |
| Full Tamil group | `indic_mmlu_pro_tamil` (14 subjects) |
| Dataset | `LinguaLift/IndicMMLU-Pro` |
| Dataset config | `tamil` |
| Evaluation type | Multiple-choice loglikelihood |
| Metric | Accuracy (`acc`) |
| Default few-shot | `0` |

The full group aggregates accuracy (weighted by size) across all 14 Tamil
subjects: biology, business, chemistry, computer science, economics,
engineering, **health**, history, law, math, other, philosophy, physics, and
psychology.

The task config uses the corrected multiple-choice setup:

```text
output_type: multiple_choice
doc_to_target: {{answer_index}}
doc_to_choice: {{options}}
metric: acc
```

## Repository Layout

```text
TamilMedicalMMLU-PRO/
├── lm_eval/
│   └── tasks/
│       └── indic_mmlu_pro/             # Portable lm-eval task definitions
│           ├── _indic_mmlu_pro_tamil.yaml   # Full Tamil group
│           ├── _default_template_yaml       # Shared task settings
│           ├── indic_mmlu_pro_tamil_health.yaml
│           ├── ... (one yaml per subject)
│           └── utils.py                      # Prompt builder + filters
├── scripts/
│   ├── serve_vllm.sh                   # Start the vLLM server
│   ├── check_server.sh                 # Sanity-check the endpoint
│   ├── run_eval.sh                     # Run a task (default: full group)
│   └── run_health.sh                   # Run only the Tamil health task
├── pyproject.toml                      # uv project + dependencies
├── HF_CARD.md                          # Hugging Face Space card
└── VERSIONS.md                         # Known-good versions
```

## Requirements

- Linux with an NVIDIA GPU (for vLLM serving)
- Python `3.12`
- [`uv`](https://docs.astral.sh/uv/)
- Hugging Face access to `LinguaLift/IndicMMLU-Pro`
- A model servable through an OpenAI-compatible `/v1/completions` endpoint

Known-good versions (from local testing on an RTX 3090):

| Component | Version |
|---|---|
| Python | `3.12.9` |
| vLLM | `0.20.0` |
| lm-eval | `0.4.4` |

## Choose Your Model

This runner is model-agnostic. You select the model once via environment
variables, and both scripts pick them up — no need to edit any files. Set these
in **each terminal** you use:

```bash
export MODEL_ID=your-org/your-model      # HF model id or local path (for serving)
export SERVED_MODEL_NAME=my-model        # the name vLLM will expose
export MODEL_NAME=my-model               # must match SERVED_MODEL_NAME (for lm-eval)
export TOKENIZER=your-org/your-model     # tokenizer used by lm-eval
```

> Example (Gemma): `MODEL_ID=google/gemma-4-E2B`, `SERVED_MODEL_NAME=gemma-4-e2b`,
> `MODEL_NAME=gemma-4-e2b`, `TOKENIZER=google/gemma-4-E2B`.

If you skip this, the scripts fall back to their built-in example defaults
(`gemma-4-e2b`).

## Quick Start

```bash
# 1. Install
git clone <your-repo-url> TamilMedicalMMLU-PRO
cd TamilMedicalMMLU-PRO
uv sync --extra vllm

# 2. Authenticate with Hugging Face (if required)
export HF_TOKEN=your_huggingface_token_here

# 3. Point the runner at your model (see "Choose Your Model")
export MODEL_ID=your-org/your-model
export SERVED_MODEL_NAME=my-model
export MODEL_NAME=my-model
export TOKENIZER=your-org/your-model

# 4. Terminal A — serve the model
./scripts/serve_vllm.sh

# 5. Terminal B — run the medical (health) evaluation (re-export the vars here too)
./scripts/run_health.sh
```

The sections below explain each step and how to customize it.

## 1. Install

```bash
uv sync                 # runner only (lm-eval)
uv sync --extra vllm    # runner + vLLM serving
```

If the dataset or model requires authentication, export your token first:

```bash
export HF_TOKEN=your_huggingface_token_here
```

> CUDA wheels for vLLM can be several GB. If a download fails due to a transient
> network/DNS issue, simply re-run the same command.

## 2. Start the Model Server

`serve_vllm.sh` launches vLLM on `127.0.0.1:8001` using the `MODEL_ID` and
`SERVED_MODEL_NAME` you exported above.

```bash
./scripts/serve_vllm.sh
```

Or set the model inline for a one-off run:

```bash
MODEL_ID=your-org/your-model SERVED_MODEL_NAME=my-model ./scripts/serve_vllm.sh
```

> Example (Gemma):
> `MODEL_ID=google/gemma-4-E2B SERVED_MODEL_NAME=gemma-4-e2b ./scripts/serve_vllm.sh`

<details>
<summary>Equivalent explicit command</summary>

```bash
uv run --extra vllm vllm serve "$MODEL_ID" \
  --served-model-name "$SERVED_MODEL_NAME" \
  --host 127.0.0.1 \
  --port 8001 \
  --trust-remote-code \
  --dtype bfloat16 \
  --max-model-len 8192 \
  --gpu-memory-utilization 0.90 \
  --max-num-seqs 64 \
  --max-num-batched-tokens 32768 \
  --enable-chunked-prefill \
  --generation-config vllm
```

</details>

## 3. Verify the Server

In a second terminal, confirm the endpoint responds:

```bash
./scripts/check_server.sh
```

Or call it directly:

```bash
curl http://127.0.0.1:8001/v1/completions \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"$MODEL_NAME\",
    \"prompt\": \"The capital of India is\",
    \"max_tokens\": 8,
    \"temperature\": 0
  }"
```

## 4. Run the Evaluation

Run only the Tamil health (medical) task:

```bash
./scripts/run_health.sh
```

Run the full Tamil group (all 14 subjects):

```bash
./scripts/run_eval.sh
```

<details>
<summary>Equivalent explicit command</summary>

```bash
uv run lm_eval \
  --include_path ./lm_eval/tasks \
  --model local-completions \
  --model_args "model=$MODEL_NAME,base_url=http://127.0.0.1:8001/v1/completions,tokenizer=$TOKENIZER,tokenizer_backend=huggingface,tokenized_requests=False,num_concurrent=32,max_length=8192,max_retries=5" \
  --tasks indic_mmlu_pro_tamil_health \
  --batch_size 8 \
  --log_samples \
  --output_path "results/$MODEL_NAME"
```

Swap `--tasks indic_mmlu_pro_tamil` to run the full group.

</details>

## Configuration

Both scripts read environment variables, so you can override defaults without
editing files.

`serve_vllm.sh`:

| Variable | Default |
|---|---|
| `MODEL_ID` | `gemma-4-e2b` |
| `SERVED_MODEL_NAME` | `gemma-4-e2b` |
| `HOST` | `127.0.0.1` |
| `PORT` | `8001` |
| `MAX_MODEL_LEN` | `8192` |
| `GPU_MEMORY_UTILIZATION` | `0.90` |
| `MAX_NUM_SEQS` | `64` |
| `MAX_NUM_BATCHED_TOKENS` | `32768` |

`run_eval.sh`:

| Variable | Default |
|---|---|
| `TASK` | `indic_mmlu_pro_tamil` |
| `MODEL_NAME` | `gemma-4-e2b` |
| `TOKENIZER` | `google/gemma-4-E2B` |
| `BASE_URL` | `http://127.0.0.1:8001/v1/completions` |
| `OUTPUT_DIR` | `results/gemma4_e2b_vllm` |
| `NUM_CONCURRENT` | `32` |
| `BATCH_SIZE` | `8` |
| `MAX_LENGTH` | `8192` |
| `MAX_RETRIES` | `5` |

`run_health.sh` is a thin wrapper that calls `run_eval.sh` with
`TASK=indic_mmlu_pro_tamil_health`.

Example:

```bash
TASK=indic_mmlu_pro_tamil_health NUM_CONCURRENT=16 BATCH_SIZE=4 ./scripts/run_eval.sh
```

## Outputs

Results are written under the output directory:

```text
results/gemma4_e2b_vllm/<model-name>/
├── results_*.json     # Aggregate accuracy
└── samples_*.jsonl    # Per-question samples (--log_samples)
```

## Troubleshooting

- **`MODEL_NAME` / `TOKENIZER` must match.** The tokenizer passed to lm-eval
  should correspond to the model vLLM is serving, or loglikelihood scoring will
  be wrong.
- **Set batch size at the top level.** Use `--batch_size`, not `batch_size`
  inside `--model_args`.
- **Keep `tokenized_requests=False`** for vLLM's OpenAI-compatible endpoint.
- **Server unstable or OOM?** Lower `NUM_CONCURRENT` to `16` or `8`, and/or
  reduce `GPU_MEMORY_UTILIZATION`.
- **Dataset access errors?** Make sure `HF_TOKEN` is exported and your account
  has access to `LinguaLift/IndicMMLU-Pro`.
- This runner uses **multiple-choice loglikelihood accuracy**, not generative
  exact-match.

## Citation

This project is a runner/wrapper only. When publishing results, please cite the
`LinguaLift/IndicMMLU-Pro` dataset and the original **MMLU-Pro** benchmark
alongside this repository. See [`CITATION.cff`](CITATION.cff).

## License

Released under the MIT License. See [`LICENSE`](LICENSE).
