Installation
============

## openSUSE Leap 16 / Tumbleweed

```bash
sudo zypper in -y cmake make gcc-c++ kf6-extra-cmake-modules \
    qt6-base-devel qt6-declarative-devel qt6-dbus-devel qt6-qt5compat-imports \
    libplasma6-devel plasma6-workspace-devel kdecoration6-devel \
    kf6-kcoreaddons-devel kf6-kconfig-devel kf6-kcolorscheme-devel \
    kf6-kpackage-devel kf6-kirigami-imports libplasma6-components \
    kf6-kcmutils-imports
```

## Building and installing

From the repository root:

```bash
sh install.sh
```

or manually:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build -j"$(nproc)"
sudo cmake --install build
```

Restart Plasma Shell so that the new applet is picked up:

```bash
systemctl --user restart plasma-plasmashell
```

## Testing without a panel

```bash
plasmawindowed org.kde.windowappmenu
```

## Uninstall

```bash
sh uninstall.sh
```

## Notes

- The widget targets Plasma 6 on Wayland.
- The official Plasma **Global Menu** applet and this applet both use the
  `org.kde.kappmenuview` D-Bus service. Do not enable both at the same time.
- Applications must export their menu through D-Bus (`com.canonical.dbusmenu`).
  Most KDE applications do; some non-KDE applications do not.
