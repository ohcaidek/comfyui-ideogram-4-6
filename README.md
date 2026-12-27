# Ideogram 4.6 — ComfyUI / Vast.ai

Phần ComfyUI lấy nguyên từ `ohcaidek/comfyui-qwen-image-2.1`: uv venv
Python 3.12 tại `/opt/comfy-venv`, PyTorch CUDA 12.8 (sm_89 + sm_120),
SageAttention 2.2 + Nunchaku, 95 custom node pack trong `nodes.txt`,
ComfyUI-Manager `security_level = weak`, bootstrap đồng bộ seed sang
`/storage/ComfyUI` (model route sang `/workspace/ComfyUI/models`), start
tự chỉnh cờ theo VRAM/RAM (4090: `--reserve-vram 3.5`; 5090:
`--disable-dynamic-vram`), luôn bật `--enable-cors-header`. Khác biệt duy
nhất so với bản Qwen: ComfyUI ghim `v0.50.0` (Ideogram 4.6 cần >= 0.48.0),
workflow đóng gói và danh sách model là của Ideogram. Model tải lúc boot,
không nằm trong image. Tổng tải khoảng 21,3 GB mỗi instance mới.

## Model tự tải

Bộ cơ bản INT8 cho card 24 GB:

| File | Thư mục | Nguồn |
|---|---|---|
| `ideogram_4.6_int8_convrot.safetensors` | `diffusion_models` | mirror ausboss của repo gated chính thức, kiểm SHA256 |
| `qwen3vl_8b_int8_convrot.safetensors` | `text_encoders` | Comfy-Org/Qwen3-VL |
| `flux2-vae.safetensors` | `vae` | Comfy-Org/Flux-2-Dev |
| `qwen3vl_8b_ideogram_4.6_magic_prompt_lora_bf16.safetensors` | `loras` | mirror ausboss, kiểm SHA256 |
| `qwen3vl_8b_ideogram_4.6_magic_prompt_keep_words_bf16.safetensors` | `loras` | ausboss Keep Words; nạp ngay sau Magic Prompt, CLIP 1 / model 0 |

LoRA thêm:

| File | Ghi chú |
|---|---|
| `lenovo_ideogram46.safetensors` | Lenovo UltraReal v1.0 Ideogram4.6 (Danrisi, Civitai), trigger `l3n0v0`, kiểm SHA256 |
| `ideogram_4_turbotime_v1.safetensors` | TurboTime few-step cho transformer INT8; 4 step khuyến nghị, 2 step thử nghiệm |
| `Ideogram46_dev_DMD2_2steps_comfy.safetensors` | DMD2 2-step của linoyts, bản chuyển layout ComfyUI của siraxe (bản gốc Diffusers không nạp được trong ComfyUI) |

Không cần `HF_TOKEN` hay `CIVITAI_TOKEN` trong template. Trọng số
Ideogram theo giấy phép non-commercial của Ideogram (thương mại khi doanh
thu năm dưới 1 triệu USD, không host dịch vụ trả phí).

## Workflow đóng gói

- `image_ideogram_4_6_text_to_image.json` — template chính thức, 12 step
- `image_ideogram_4_6_image_edit.json` — template chính thức, sửa ảnh + Snapback
- `ideogram46_turbotime_2step_text_to_image.json` / `_image_edit.json`
- `ideogram46_turbotime_4step_text_to_image.json` / `_image_edit.json`

Workflow mẫu chỉ ghi đè khi chưa tồn tại trong
`/storage/ComfyUI/user/default/workflows`.

## Build và chạy

- Local Docker: `docker build -t comfyui-ideogram-4-6 .`
- GitHub Actions: push `main` hoặc chạy **Build and Push ComfyUI Ideogram
  4.6 Image** thủ công; image `ghcr.io/ohcaidek/comfyui-ideogram-4-6:latest`.
- Vast.ai: Jupyter + SSH, on-start `entrypoint.sh`; Portal `1111`, `8080`,
  `8188` với ComfyUI backend `18188`. Mount volume bền tại `/storage`,
  không bao giờ mount vào `/workspace`. Đặt `AUTO_DOWNLOAD_MODELS=false`
  để bỏ qua tải model.
- Dữ liệu người dùng ở `/storage/ComfyUI`; log tải model:
  `/workspace/logs/download-models.log`.
- Card 24 GB (4090 / RTX PRO 4000): dynamic VRAM để mặc định, bắt đầu ở
  2 MP theo template. Chưa smoke test trên GPU.
