# syntax=docker/dockerfile:1
FROM vastai/base-image:cuda-12.8.1-auto
ARG COMFYUI_REF=v0.50.0
ARG TORCH_INDEX_URL=https://download.pytorch.org/whl/cu128
ENV PIP_NO_CACHE_DIR=1 PYTHONUNBUFFERED=1 COMFYUI_PORT=18188 AUTO_DOWNLOAD_MODELS=true
USER root
RUN apt-get update && apt-get install -y --no-install-recommends git aria2 curl python3-venv ca-certificates libgl1 libglib2.0-0t64 && rm -rf /var/lib/apt/lists/*
RUN git clone --depth 1 --branch "$COMFYUI_REF" https://github.com/Comfy-Org/ComfyUI.git /opt/ComfyUI-seed && \
    python3 -m venv /opt/comfy-venv && \
    /opt/comfy-venv/bin/pip install --index-url "$TORCH_INDEX_URL" torch torchvision && \
    /opt/comfy-venv/bin/pip freeze | grep -E '^torch(vision)?==' > /opt/torch-constraints.txt && \
    /opt/comfy-venv/bin/pip install -c /opt/torch-constraints.txt -r /opt/ComfyUI-seed/requirements.txt
COPY workflows/ /opt/ideogram46-workflows/
COPY config/extra_model_paths.yaml /opt/ideogram46-model-paths.yaml
COPY config/comfyui.conf /etc/supervisor/conf.d/comfyui.conf
COPY --chmod=755 config/60-comfy-bootstrap.sh /etc/vast_boot.d/60-comfy-bootstrap.sh
COPY --chmod=755 scripts/*.sh /usr/local/bin/
