#!/usr/bin/env bash
set -euo pipefail
base=/storage/ComfyUI
mkdir -p "$base"/{input,output,temp,user/default/workflows} /workspace/{logs,tmp} /workspace/ComfyUI/models/{diffusion_models,text_encoders,vae,loras}
for workflow in /opt/ideogram46-workflows/*.json; do
  dest="$base/user/default/workflows/${workflow##*/}"
  if [[ ! -e "$dest" ]]; then cp "$workflow" "$dest"; fi
done
