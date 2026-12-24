# Window AppMenu Applet

This is a Plasma 6 applet that shows the current window's application menu in your
panels. It is the Plasma 6 port of the original Plasma 5/Latte Dock applet.

A panel on each monitor keeps showing the menu of the last active window on that
screen, so two applications on two monitors can show their menus at the same time.

# Features

- Plasma 6 / KF6 / Qt6 port, works under Wayland
- Full application menu in horizontal panels
- Compact single-button mode
- Fill the available panel width optionally
- Scroll through menus when there is not enough space
- Menu color schemes
- Spacing customization
- Maximize/restore the active window with double click or mouse wheel
- Drag the last active window from the empty applet area, optionally only when it is maximized
- Optional filters: only globally active window, only maximized windows
- Per-screen last active window tracking (two monitors, two menus)

# Requires

- Plasma >= 6.0 (tested with 6.4.2)
- KF6 >= 6.0 (tested with 6.16.0)
- Qt >= 6.5 (tested with 6.9.1)
- A Wayland session (X11 is not actively tested)

**Qt elements**: Core, Gui, Widgets, Quick, Qml, DBus, Qt5Compat.GraphicalEffects

**KF6 elements**: CoreAddons, Config, ColorScheme, Package

**Plasma elements**: libplasma, KDecoration3, plasma-workspace (TaskManager QML module)

# Install

On openSUSE Leap 16 the required development packages are already available in the
standard repositories:

```bash
sudo zypper in -y cmake make gcc-c++ kf6-extra-cmake-modules \
    qt6-base-devel qt6-declarative-devel qt6-dbus-devel qt6-qt5compat-imports \
    libplasma6-devel plasma6-workspace-devel kdecoration6-devel \
    kf6-kcoreaddons-devel kf6-kconfig-devel kf6-kcolorscheme-devel \
    kf6-kpackage-devel kf6-kirigami-imports libplasma6-components \
    kf6-kcmutils-imports
```

Then build and install:

```bash
sh install.sh
```

After installation restart Plasma Shell:

```bash
systemctl --user restart plasma-plasmashell
```

Then add **Window AppMenu** to your panel.

To test without a panel:

```bash
plasmawindowed org.kde.windowappmenu
```

> **Note:** The official *Global Menu* applet (`org.kde.plasma.appmenu`) registers the
> same `org.kde.kappmenuview` D-Bus service. Do not use both applets at the same time.

# Per-screen menus

Each applet instance tracks the last active window on its own screen. This restores
the old multi-monitor behavior where a panel on each screen shows its own application
menu. If you prefer the menu to be shown only on the screen with the globally active
window, enable **Only show menu from the globally active window** in the applet
settings.

# Authors

- **George Smith** <georgy.smith.rus@gmail.com> — Plasma 6 port
- **Michail Vourlakos** — author

Repository: <https://github.com/gdsmithrus/applet-window-appmenu>
