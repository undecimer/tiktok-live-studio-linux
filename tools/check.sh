#!/usr/bin/env bash
set -euo pipefail
cd "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
bash -n tiktok-live-studio install.sh tiktok-live-studio-picker tools/check.sh
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck -S warning tiktok-live-studio install.sh tiktok-live-studio-picker tools/check.sh
fi
python3 -m py_compile ksm-exec tools/extract-exe-icon.py tiktok-live-studio-capture
if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate tiktok-live-studio.desktop
  desktop-file-validate tiktok-live-studio-cambiar-captura.desktop
  desktop-file-validate tiktok-live-studio-nueva-captura.desktop
fi
TMPHOME=$(mktemp -d)
trap 'rm -rf "$TMPHOME"' EXIT
HOME="$TMPHOME" XDG_DATA_HOME="$TMPHOME/.local/share" XDG_CONFIG_HOME="$TMPHOME/.config" ./install.sh --with-obs-audio >/dev/null
HOME="$TMPHOME" XDG_DATA_HOME="$TMPHOME/.local/share" XDG_CONFIG_HOME="$TMPHOME/.config" "$TMPHOME/.local/bin/tiktok-live-studio" status >/dev/null
HOME="$TMPHOME" XDG_DATA_HOME="$TMPHOME/.local/share" XDG_CONFIG_HOME="$TMPHOME/.config" ./install.sh --uninstall >/dev/null
test ! -e "$TMPHOME/.local/bin/tiktok-live-studio"
echo "[OK] All checks passed."
