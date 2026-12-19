# Maintainer: Decim (fork of Helminth117/tiktok-live-studio-linux)
pkgname=tiktok-live-studio-wine
pkgver=1.7.0
pkgrel=1
pkgdesc="TikTok LIVE Studio (Windows) on Linux via umu-launcher/Proton with KSM RAM deduplication and OBS/PipeWire support"
arch=('x86_64')
url="https://github.com/undecimer/tiktok-live-studio-linux"
license=('0BSD' 'LGPL-2.1-or-later')
depends=('bash' 'curl' 'jq' 'umu-launcher' 'xdg-user-dirs' 'xdg-utils'
         'python' 'python-gobject' 'gstreamer' 'gst-plugins-base' 'gst-plugins-good'
         'gst-plugin-pipewire' 'xdg-desktop-portal')
optdepends=('zenity: dialogs when launched from the application menu'
            'wl-clipboard: copy extra capture Link URLs to clipboard'
            'v4l2loopback-dkms: OBS Virtual Camera / DroidCam support (<10 /dev/videoN nodes)'
            'xdg-desktop-portal-hyprland: screen capture on Hyprland'
            'xdg-desktop-portal-wlr: screen capture on Sway and wlroots'
            'xdg-desktop-portal-gnome: screen capture on GNOME'
            'xdg-desktop-portal-kde: screen capture on KDE Plasma')
options=('!strip' '!debug')
source=(
        'tiktok-live-studio'
        'tiktok-live-studio-capture'
        'tiktok-live-studio-picker'
        'ksm-exec'
        'tools/extract-exe-icon.py'
        'tiktok-live-studio.desktop'
        'tiktok-live-studio-cambiar-captura.desktop'
        'tiktok-live-studio-nueva-captura.desktop'
        'tiktok-live-studio.svg'
        'mmdevapi.dll'
        'mmdevapi-device-topology.patch'
        'winex11.so'
        'winex11-screen-capture.patch'
        'LICENSE'
        'COPYING.LIB'
)
sha256sums=(
            'ef40eeda2954211da5bcc940f74374e2508688ba6d00f88b91b7ab1e8d8f07df'
            'bd18e4f6f5d968f3a2112cdc38c5f1c56a04929473caf79863051a186ef73a1b'
            '885883c779d6d90d279bf35054169950a70a3fcd76da7f8d2e4c12947fd6e05d'
            'b651b32d0b52feb9ebac1d9ddb6c5f81dbddd8454a38973af8c1bee39502e6ab'
            '91f4294ebba90e43311a92db0b87a32a8998e86475bdc464c3d80ad385ade47c'
            '456ef04418a8ce085bfbeb5f0ac3ba06e71382e6bdebccb8653f01a43f3fbf48'
            '8695816749bb38a351b6bd7c44d5fd1d2f6c4c6e80038c9c8e1360ef9c92ac5f'
            'a8e3c4f3c3e33f99d68244a43a5fc8ff6fb59d1a3da4505465da4b47bb68f768'
            'a8ec3a4b88bf16dd1af1c8b97c51ec9143d1005269276935adee67ec79626417'
            '668fb71bc5bc7599301f6bde780188aa0c4b6f2e1f74ce15fc183d1650fb2e15'
            '5c17760dfa02a772b1c4963cbe412345e1ff726390f63012d161eb3f3be09144'
            'c66977cdd1b39ff64a90d9771409726c94573732894ddd6cb4763faf165424e2'
            '55f83f9ba2bb1fb5728418cb09dcf33ef9787c413ee2704e452e041cf6f32351'
            'd96b03bc7c276da218bd31dea3aa445b10afaf184396ef824bf6739fd018f29b'
            'e237fa56668030e928551ddd60f05df5fe957f75eab874bbd017e085ed722e7c'
)

package() {
  install -Dm755 tiktok-live-studio "$pkgdir/usr/bin/tiktok-live-studio"
  install -Dm755 tiktok-live-studio-capture "$pkgdir/usr/lib/tiktok-live-studio/tiktok-live-studio-capture"
  install -Dm755 tiktok-live-studio-picker "$pkgdir/usr/lib/tiktok-live-studio/tiktok-live-studio-picker"
  install -Dm755 ksm-exec "$pkgdir/usr/lib/tiktok-live-studio/ksm-exec"
  install -Dm755 extract-exe-icon.py "$pkgdir/usr/lib/tiktok-live-studio/extract-exe-icon.py"
  install -Dm644 tiktok-live-studio.desktop "$pkgdir/usr/share/applications/tiktok-live-studio.desktop"
  install -Dm644 tiktok-live-studio-cambiar-captura.desktop "$pkgdir/usr/share/applications/tiktok-live-studio-cambiar-captura.desktop"
  install -Dm644 tiktok-live-studio-nueva-captura.desktop "$pkgdir/usr/share/applications/tiktok-live-studio-nueva-captura.desktop"
  install -Dm644 tiktok-live-studio.svg "$pkgdir/usr/share/icons/hicolor/scalable/apps/tiktok-live-studio.svg"
  install -Dm644 mmdevapi.dll "$pkgdir/usr/share/tiktok-live-studio/mmdevapi.dll"
  install -Dm644 mmdevapi-device-topology.patch "$pkgdir/usr/share/tiktok-live-studio/mmdevapi-device-topology.patch"
  install -Dm644 winex11.so "$pkgdir/usr/share/tiktok-live-studio/winex11.so"
  install -Dm644 winex11-screen-capture.patch "$pkgdir/usr/share/tiktok-live-studio/winex11-screen-capture.patch"
  install -Dm644 LICENSE "$pkgdir/usr/share/licenses/$pkgname/LICENSE"
  install -Dm644 COPYING.LIB "$pkgdir/usr/share/licenses/$pkgname/COPYING.LIB"
}
