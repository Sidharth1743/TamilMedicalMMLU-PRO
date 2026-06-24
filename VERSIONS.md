# Version Notes

Known-good versions from local testing:

```text
Python: 3.12.9
vLLM: 0.20.0
lm-eval: 0.4.4
Default task: indic_mmlu_pro_tamil
Health task: indic_mmlu_pro_tamil_health
Dataset: LinguaLift/IndicMMLU-Pro, tamil config
Endpoint: OpenAI-compatible completions, http://127.0.0.1:8001/v1/completions
```

Install:

```bash
uv sync
```

Install with vLLM support:

```bash
uv sync --extra vllm
```

Verify:

```bash
uv run python -V
uv run lm_eval --help
uv run --extra vllm vllm --version
```
