# Sourced before Supervisor starts.
/usr/local/bin/ideogram46-bootstrap.sh || echo '[ideogram46] Bootstrap failed'
_ideogram_port="${COMFYUI_PORT:-18188}"
case "${PORTAL_CONFIG:-}" in
  *":ComfyUI"*) ;;
  *) export PORTAL_CONFIG="${PORTAL_CONFIG:+${PORTAL_CONFIG}|}localhost:8188:${_ideogram_port}:/:ComfyUI" ;;
esac
unset _ideogram_port
