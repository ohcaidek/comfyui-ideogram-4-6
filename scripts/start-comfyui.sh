#!/usr/bin/env bash
set -euo pipefail
export TMPDIR=/workspace/tmp
cd /opt/ComfyUI-seed
read -r -a args <<< "${COMFYUI_ARGS:---enable-cors-header --reserve-vram 2}"
exec /opt/comfy-venv/bin/python main.py --listen 0.0.0.0 --port "${COMFYUI_PORT:-18188}" \
  --base-directory /storage/ComfyUI --extra-model-paths-config /opt/ideogram46-model-paths.yaml "${args[@]}"
