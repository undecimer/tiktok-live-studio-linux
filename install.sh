#!/usr/bin/env bash
# Cross-distro installer for TikTok LIVE Studio on Linux (Fedora, Ubuntu/Debian, Arch, openSUSE).
# Installs user-scoped under ~/.local by default (no root required for base install).
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BIN_DIR="$HOME/.local/bin"
LIB_DIR="$HOME/.local/lib/tiktok-live-studio"
SHARE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/tiktok-live-studio"
APPS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
ICONS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor"
PW_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/pipewire/pipewire.conf.d"

WITH_OBS_AUDIO=0
WITH_KSM=0
WITH_V4L2=0
UNINSTALL=0

usage() {
    cat << 'EOF'
Usage: ./install.sh [OPTIONS]

Options:
  --with-obs-audio     Install PipeWire OBS -> TikTok virtual audio bridge (~/.config/pipewire)
  --with-ksm           Enable Linux KSM via /etc/tmpfiles.d/ksm.conf (uses sudo; saves ~5-6 GiB RAM)
  --with-v4l2loopback  Install /etc/modprobe.d/v4l2loopback.conf with single-digit video_nr=4,5 (uses sudo)
  --all                Enable --with-obs-audio, --with-ksm, and --with-v4l2loopback
  --uninstall          Remove user-scoped launcher, helpers, desktop files, and icons (keeps Wine prefix)
  -h, --help           Show this help message
EOF
}

while (($#)); do
    case "$1" in
        --with-obs-audio) WITH_OBS_AUDIO=1 ;;
        --with-ksm) WITH_KSM=1 ;;
        --with-v4l2loopback) WITH_V4L2=1 ;;
        --all) WITH_OBS_AUDIO=1; WITH_KSM=1; WITH_V4L2=1 ;;
        --uninstall) UNINSTALL=1 ;;
        -h|--help) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

refresh_caches() {
    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1 && [[ -d "$ICONS_DIR" ]]; then
        gtk-update-icon-cache -f -t "$ICONS_DIR" >/dev/null 2>&1 || true
    fi
}

do_uninstall() {
    rm -f "$BIN_DIR/tiktok-live-studio"
    rm -rf "$LIB_DIR"
    rm -f "$SHARE_DIR/mmdevapi.dll" "$SHARE_DIR/mmdevapi-device-topology.patch" \
          "$SHARE_DIR/winex11.so" "$SHARE_DIR/winex11-screen-capture.patch"
    rm -f "$APPS_DIR/tiktok-live-studio.desktop" \
          "$APPS_DIR/tiktok-live-studio-cambiar-captura.desktop" \
          "$APPS_DIR/tiktok-live-studio-nueva-captura.desktop"
    rm -f "$ICONS_DIR/scalable/apps/tiktok-live-studio.svg" \
          "$ICONS_DIR/256x256/apps/tiktok-live-studio.png"
    refresh_caches
    echo "Removed TikTok LIVE Studio user-scoped files."
    echo "Note: Wine prefix ($SHARE_DIR/prefix) was preserved. Remove manually if desired."
    exit 0
}

((UNINSTALL)) && do_uninstall

check_deps() {
    local missing=()
    for cmd in curl jq python3; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done
    if ! command -v umu-run >/dev/null 2>&1 && [[ ! -x "$BIN_DIR/umu-run" ]]; then
        missing+=("umu-launcher (umu-run)")
    fi
    if ((${#missing[@]} > 0)); then
        echo "Warning: missing recommended dependencies: ${missing[*]}" >&2
        if command -v dnf >/dev/null 2>&1; then
            echo "  Fedora: sudo dnf install curl jq python3 python3-gobject gstreamer1-plugins-base gstreamer1-plugins-good pipewire-gstreamer zenity" >&2
            echo "  umu-launcher: https://github.com/Open-Wine-Components/umu-launcher/releases" >&2
        elif command -v apt >/dev/null 2>&1; then
            echo "  Ubuntu/Debian: sudo apt install curl jq python3 python3-gi gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-pipewire zenity" >&2
        elif command -v pacman >/dev/null 2>&1; then
            echo "  Arch: sudo pacman -S curl jq umu-launcher python python-gobject gstreamer gst-plugins-base gst-plugins-good gst-plugin-pipewire" >&2
        fi
    fi
}

install_desktop_file() {
    local src=$1 dst=$2
    sed "s|^Exec=tiktok-live-studio|Exec=$BIN_DIR/tiktok-live-studio|" "$src" > "$dst"
    chmod 644 "$dst"
}

echo "==> Installing TikTok LIVE Studio launcher and helpers into ~/.local ..."
mkdir -p "$BIN_DIR" "$LIB_DIR" "$SHARE_DIR" "$APPS_DIR" "$ICONS_DIR/scalable/apps"

install -m755 "$SCRIPT_DIR/tiktok-live-studio" "$BIN_DIR/tiktok-live-studio"
install -m755 "$SCRIPT_DIR/tiktok-live-studio-capture" "$LIB_DIR/tiktok-live-studio-capture"
install -m755 "$SCRIPT_DIR/tiktok-live-studio-picker" "$LIB_DIR/tiktok-live-studio-picker"
install -m755 "$SCRIPT_DIR/ksm-exec" "$LIB_DIR/ksm-exec"
install -m755 "$SCRIPT_DIR/tools/extract-exe-icon.py" "$LIB_DIR/extract-exe-icon.py"

install -m644 "$SCRIPT_DIR/mmdevapi.dll" "$SHARE_DIR/mmdevapi.dll"
install -m644 "$SCRIPT_DIR/mmdevapi-device-topology.patch" "$SHARE_DIR/mmdevapi-device-topology.patch"
install -m644 "$SCRIPT_DIR/winex11.so" "$SHARE_DIR/winex11.so"
install -m644 "$SCRIPT_DIR/winex11-screen-capture.patch" "$SHARE_DIR/winex11-screen-capture.patch"

install -m644 "$SCRIPT_DIR/tiktok-live-studio.svg" "$ICONS_DIR/scalable/apps/tiktok-live-studio.svg"
install_desktop_file "$SCRIPT_DIR/tiktok-live-studio.desktop" "$APPS_DIR/tiktok-live-studio.desktop"
install_desktop_file "$SCRIPT_DIR/tiktok-live-studio-cambiar-captura.desktop" "$APPS_DIR/tiktok-live-studio-cambiar-captura.desktop"
install_desktop_file "$SCRIPT_DIR/tiktok-live-studio-nueva-captura.desktop" "$APPS_DIR/tiktok-live-studio-nueva-captura.desktop"

if ((WITH_OBS_AUDIO)); then
    echo "==> Installing PipeWire OBS -> TikTok virtual audio bridge ..."
    mkdir -p "$PW_DIR"
    install -m644 "$SCRIPT_DIR/extras/99-obs-tiktok-cable.conf" "$PW_DIR/99-obs-tiktok-cable.conf"
    if command -v systemctl >/dev/null 2>&1; then
        systemctl --user restart pipewire pipewire-pulse wireplumber >/dev/null 2>&1 || true
    fi
fi

if ((WITH_KSM)); then
    echo "==> Enabling Linux KSM (/etc/tmpfiles.d/ksm.conf, requires sudo) ..."
    sudo install -Dm644 "$SCRIPT_DIR/extras/ksm.conf" /etc/tmpfiles.d/ksm.conf
    sudo systemd-tmpfiles --create /etc/tmpfiles.d/ksm.conf
fi

if ((WITH_V4L2)); then
    echo "==> Installing /etc/modprobe.d/v4l2loopback.conf (<10 device nodes for Wine qcap.so, requires sudo) ..."
    sudo install -Dm644 "$SCRIPT_DIR/extras/v4l2loopback.conf" /etc/modprobe.d/v4l2loopback.conf
    echo "    Reload v4l2loopback or reboot to apply (sudo modprobe -r v4l2loopback && sudo modprobe v4l2loopback)."
fi

refresh_caches
check_deps

echo ""
echo "[OK] TikTok LIVE Studio installed to $BIN_DIR/tiktok-live-studio"
echo "     Run 'tiktok-live-studio status' to verify dependencies, KSM, cameras, and audio."
echo "     Launch 'TikTok LIVE Studio' from your application menu or run 'tiktok-live-studio'."
