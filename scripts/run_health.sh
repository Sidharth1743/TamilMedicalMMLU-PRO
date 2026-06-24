#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TASK=indic_mmlu_pro_tamil_health "$ROOT/scripts/run_eval.sh"
