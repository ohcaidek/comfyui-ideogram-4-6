#!/usr/bin/env bash
set -euo pipefail
case "${AUTO_DOWNLOAD_MODELS:-true}" in false|0) exit 0;; esac
root=/workspace/ComfyUI/models

# download <folder> <name> <bytes> <url> [sha256]
download() {
  local folder="$1" name="$2" bytes="$3" url="$4" sha="${5:-}" dir file staging
  dir="$root/$folder"; file="$dir/$name"; staging="$dir/.downloads"
  mkdir -p "$staging"
  if [[ -f "$file" && "$(stat -c %s "$file")" == "$bytes" && ! -e "$file.aria2" ]]; then
    echo "[SKIP] $name"; return
  fi
  echo "[DOWNLOAD] $name"
  if ! aria2c -c -x 8 -s 8 -k 4M --max-tries=4 --retry-wait=5 --auto-file-renaming=false \
    -d "$staging" -o "$name" "$url"; then
    # Civitai's signed B2 URL rejects aria2 multi-connection with 403;
    # a single curl connection works.
    echo "[RETRY-CURL] $name"
    rm -f "$staging/$name" "$staging/$name.aria2"
    curl -fSL --retry 3 -o "$staging/$name" "$url"
  fi
  if [[ "$(stat -c %s "$staging/$name")" != "$bytes" ]]; then
    echo "[ERROR] Unexpected file size: $name" >&2; return 1
  fi
  if [[ -n "$sha" ]]; then
    echo "$sha  $staging/$name" | sha256sum -c - >/dev/null || {
      echo "[ERROR] SHA256 mismatch: $name" >&2; return 1
    }
  fi
  mv -f "$staging/$name" "$file"
}

hf=https://huggingface.co

# --- Ideogram 4.6 basic INT8 set (24 GB cards) ---
# Diffusion + Magic Prompt LoRA: exact copies on the ausboss mirror of the
# gated ideogram-ai/Ideogram-4.6-dev-Comfy repo, verified by SHA256, so no
# HF_TOKEN is needed in the Vast.ai template. Ideogram non-commercial
# licence still applies.
download diffusion_models ideogram_4.6_int8_convrot.safetensors 9588217306 \
  "$hf/ausboss/Ideogram-4.6-dev-Comfy/resolve/main/diffusion_models/ideogram_4.6_int8_convrot.safetensors" \
  065b12b2ccd96cf7a79a89d8bb8bd932e7fd756b24ed249c980d1a712042d5af
download text_encoders qwen3vl_8b_int8_convrot.safetensors 9350798360 \
  "$hf/Comfy-Org/Qwen3-VL/resolve/main/text_encoders/qwen3vl_8b_int8_convrot.safetensors"
download vae flux2-vae.safetensors 336213556 \
  "$hf/Comfy-Org/Flux-2-Dev/resolve/main/split_files/vae/flux2-vae.safetensors"
download loras qwen3vl_8b_ideogram_4.6_magic_prompt_lora_bf16.safetensors 840052936 \
  "$hf/ausboss/Ideogram-4.6-dev-Comfy/resolve/main/loras/qwen3vl_8b_ideogram_4.6_magic_prompt_lora_bf16.safetensors" \
  6619532aa6cd3ee869a5efeb7f808b35fbdf48c0e96e52bcba24fdcedf2670c0
# Keep Words: load right after Magic Prompt LoRA, CLIP strength 1, model 0.
download loras qwen3vl_8b_ideogram_4.6_magic_prompt_keep_words_bf16.safetensors 1798664 \
  "$hf/ausboss/Ideogram-4.6-Magic-Prompt-Keep-Words/resolve/main/loras/qwen3vl_8b_ideogram_4.6_magic_prompt_keep_words_bf16.safetensors"

# --- Extra LoRAs ---
# Lenovo UltraReal v1.0 Ideogram4.6 (Danrisi, Civitai 1662740@3511689,
# trigger word: l3n0v0).
download loras lenovo_ideogram46.safetensors 105892528 \
  "https://civitai.com/api/download/models/3511689?fileId=3427312" \
  f3e4fd4fabcb2eb90d1c5d23e7ead58505122baa7f5141de93286fa0eac81ebd
# TurboTime few-step LoRA, ComfyUI layout, for the INT8 transformer
# (akhaliq transfer of ostris Ideogram 4 TurboTime; 2 steps experimental,
# 4 steps recommended).
download loras ideogram_4_turbotime_v1.safetensors 846778576 \
  "$hf/akhaliq/Ideogram-4.6-dev-TurboTime/resolve/main/ideogram_4_turbotime_v1.safetensors"
# DMD2 2-step LoRA (linoyts), ComfyUI-layout conversion by siraxe; the raw
# linoyts file is Diffusers layout and does not load in ComfyUI.
download loras Ideogram46_dev_DMD2_2steps_comfy.safetensors 140395160 \
  "$hf/siraxe/FUSION_ideogram_4.6/resolve/main/Ideogram46_dev_DMD2_2steps_comfy.safetensors"

echo '[ideogram46] All model files are ready.'
