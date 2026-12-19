# TikTok LIVE Studio on Linux (Cross-Distro Fork)

Unofficial cross-distro launcher and streamer toolkit to run **TikTok LIVE Studio** (Windows) on Linux via [umu-launcher](https://github.com/Open-Wine-Components/umu-launcher) and [GE-Proton](https://github.com/GloriousEggroll/proton-ge-custom), with patched Wine audio/capture modules, automatic **~5–6 GiB RAM deduplication (KSM)**, **OBS Virtual Camera** `< 10` device support, and a **PipeWire OBS → TikTok audio bridge**.

> **Upstream attribution:** Forked from [Helminth117/tiktok-live-studio-linux](https://github.com/Helminth117/tiktok-live-studio-linux), which authored the `mmdevapi.dll` `IDeviceTopology` audio fix, `winex11.so` Wayland ScreenCast capture bridge, capture helper, picker, and Arch `PKGBUILD`. All upstream licenses (`0BSD` and `LGPL-2.1-or-later`) are preserved in [`LICENSE`](LICENSE) and [`COPYING.LIB`](COPYING.LIB).
>
> *Not affiliated with TikTok or ByteDance. TikTok LIVE Studio is not redistributed here: the launcher downloads the official installer directly from TikTok's servers.*

## What This Fork Adds

| Improvement | Why It Matters |
| :--- | :--- |
| **Cross-distro `install.sh`** | Works out of the box on **Fedora**, **Ubuntu/Debian**, **openSUSE**, and **Arch** (user-scoped under `~/.local`, zero root required for base install; Arch `PKGBUILD` also preserved) |
| **Login / QR & Reopen Crash Fix** | Automatically disables `metasecml.dll` (`metasecml.dll.disabled`), launches `TikTok LIVE Studio.exe` directly ahead of the flaky updater launcher, and fixes `launcher_config.json` lookup |
| **KSM RAM Deduplication (~5.5–6 GiB saved)** | Launches under `ksm-exec` (`prctl(PR_SET_MEMORY_MERGE)` on Linux 6.4+) + optional `/etc/tmpfiles.d/ksm.conf` to deduplicate TikTok LIVE Studio's multi-process Chromium memory footprint |
| **OBS Virtual Camera Fix (`< 10` nodes)** | Documents and optionally configures `v4l2loopback` with single-digit `/dev/videoN` nodes (`video_nr=4,5`, `exclusive_caps=1,1`) so Wine's DirectShow `qcap.so` actually detects **OBS Virtual Camera** & **DroidCam** |
| **PipeWire OBS → TikTok Audio Bridge** | Optional `--with-obs-audio` loopback config (`99-obs-tiktok-cable.conf`) to route OBS audio cleanly into TikTok LIVE Studio |
| **Official `.exe` Icon Extraction** | Automatically extracts the official 256×256 PNG icon from `TikTok LIVE Studio.exe` (pure Python, zero extra deps) for crisp GNOME/KDE dock icons |
| **Built-in Diagnostics (`status`)** | `tiktok-live-studio status` checks prefix, installed version, `metasecml.dll`, KSM memory savings, `< 10` cameras, and PipeWire audio bridge in one view |

Tested on **Fedora 45 (GNOME 51 / Wayland / PipeWire)** with **AMD Radeon RX 9060 XT**, **OBS Studio (Aitum Vertical Virtual Camera)**, **DroidCam**, **TikTok LIVE Studio 1.41.x**, and **GE-Proton11-11**.

---

## Quick Install (Fedora, Ubuntu/Debian, openSUSE, Arch)

### 1. Install Prerequisites

- **Fedora:**
  ```bash
  sudo dnf install curl jq python3 python3-gobject gstreamer1-plugins-base gstreamer1-plugins-good pipewire-gstreamer zenity
  ```
  Install `umu-launcher` (`umu-run` in `~/.local/bin` or via package from [umu-launcher releases](https://github.com/Open-Wine-Components/umu-launcher/releases)).
- **Ubuntu / Debian:**
  ```bash
  sudo apt install curl jq python3 python3-gi gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-pipewire zenity
  ```
- **Arch Linux:**
  ```bash
  sudo pacman -S curl jq umu-launcher python python-gobject gstreamer gst-plugins-base gst-plugins-good gst-plugin-pipewire
  ```
  *(Or build the Arch package directly with `makepkg -si`.)*

### 2. Run the Installer

```bash
git clone https://github.com/undecimer/tiktok-live-studio-linux.git
cd tiktok-live-studio-linux

# Base user-scoped install (no sudo):
./install.sh

# Or full streamer setup (user install + PipeWire OBS audio bridge + KSM RAM savings + <10 v4l2loopback):
./install.sh --all
```

Optional flags can also be picked individually:
- `./install.sh --with-obs-audio` — installs `~/.config/pipewire/pipewire.conf.d/99-obs-tiktok-cable.conf`
- `./install.sh --with-ksm` — enables Linux KSM via `/etc/tmpfiles.d/ksm.conf` (saves ~5.5–6 GiB RAM)
- `./install.sh --with-v4l2loopback` — installs `/etc/modprobe.d/v4l2loopback.conf` (`video_nr=4,5`, `exclusive_caps=1,1`)
- `./install.sh --uninstall` — removes user-scoped files (keeps your Wine prefix & login session)

Then launch **TikTok LIVE Studio** from your app grid/menu or run:
```bash
tiktok-live-studio
```

---

## Streamer Setup: OBS Vertical Canvas → TikTok LIVE Studio

Using **OBS Studio** (with **Aitum Vertical** or standard Virtual Camera) as your single scene compositor and feeding it into TikTok LIVE Studio as a camera + mic source is the most stable and responsive workflow on Linux:

### 1. Virtual Camera (`v4l2loopback` `< 10` Fix)
Wine's DirectShow webcam backend (`qcap.so`) **only enumerates `/dev/video0` through `/dev/video9`**. By default, `v4l2loopback` often creates `/dev/video10+`, making OBS Virtual Camera invisible inside TikTok LIVE Studio even though Discord sees it.

Installing [`extras/v4l2loopback.conf`](extras/v4l2loopback.conf) (via `./install.sh --with-v4l2loopback`) forces single-digit nodes:
```conf
options v4l2loopback devices=2 video_nr=4,5 card_label="DroidCam Virtual Camera,OBS Virtual Camera" exclusive_caps=1,1
```
- **Fedora with Secure Boot:** Install `akmod-v4l2loopback` from RPM Fusion Free, enroll your local MOK key (`sudo kmodgenca -a && sudo mokutil --import /etc/pki/akmods/certs/public_key.der`), reboot to enroll, then reload `v4l2loopback`.

### 2. Virtual Audio Cable (PipeWire)
Installing [`extras/99-obs-tiktok-cable.conf`](extras/99-obs-tiktok-cable.conf) (via `./install.sh --with-obs-audio`) creates a zero-latency PipeWire virtual cable:
1. In **OBS Studio → Settings → Audio → Monitoring Device**, select **`OBS to TikTok (Send from OBS)`** and set **Monitor and Output** on the audio tracks you want TikTok viewers to hear.
2. In **TikTok LIVE Studio → Audio**, select **`OBS to TikTok (Mic for TikTok)`** as your microphone input.

### 3. Cutting RAM Usage by ~5.5–6 GiB (Linux KSM)
TikTok LIVE Studio spawns many Chromium/Electron helper processes that duplicate gigabytes of identical memory pages under Wine.
- The launcher automatically invokes `ksm-exec` (`prctl(PR_SET_MEMORY_MERGE, 1)`, Linux 6.4+), which opts the entire Wine process tree into Kernel Samepage Merging (set `TTLS_KSM=0` to disable).
- Installing [`extras/ksm.conf`](extras/ksm.conf) (via `./install.sh --with-ksm`) enables KSM with low CPU overhead (`advisor_max_cpu = 5%`, `smart_scan = 1`).
- Check live deduplicated RAM anytime with:
  ```bash
  tiktok-live-studio status
  ```

---

## Commands & Environment Variables

```bash
tiktok-live-studio                 # Launch (auto-installs or updates silently first)
tiktok-live-studio status          # Show prefix, version, metasecml, KSM savings, cameras, audio bridge
tiktok-live-studio install [EXE]   # Install from a specific official .exe
tiktok-live-studio winecfg         # Open winecfg for the TikTok prefix
tiktok-live-studio winetricks ...  # Run winetricks inside the prefix
tiktok-live-studio reset           # Delete the prefix (resets login/session)
tiktok-live-studio cambiar-captura # Re-pick Wayland ScreenCast source
tiktok-live-studio nueva-captura   # Add an extra local Link capture source
```

Key environment variables:
- `TTLS_PREFIX` — custom Wine prefix path (default: `~/.local/share/tiktok-live-studio/prefix`)
- `TTLS_KSM=0` — disable `PR_SET_MEMORY_MERGE` KSM wrapper
- `PROTONPATH` — override Proton directory (default: `GE-Proton11-11`, matched to `mmdevapi.dll` and `winex11.so`)

---

## Credits & Licensing

- **Upstream project:** [Helminth117/tiktok-live-studio-linux](https://github.com/Helminth117/tiktok-live-studio-linux) (`mmdevapi-device-topology.patch`, `winex11-screen-capture.patch`, `tiktok-live-studio-capture`, `tiktok-live-studio-picker`, and the original launcher & `PKGBUILD`).
- **License:** Launcher, installer, `ksm-exec`, icon extractor, desktop files, `extras/`, and `PKGBUILD` are **Zero-Clause BSD (`0BSD`)**. Wine-derived `mmdevapi.dll`, `winex11.so`, and `.patch` files are **LGPL-2.1-or-later** ([`COPYING.LIB`](COPYING.LIB)).
