### CHANGELOG

#### Version 0.9.2

* add optional dragging of the active window from the empty applet area
* optionally restrict window dragging to maximized windows
* keep the maximized-only option disabled until window dragging is enabled
* release the stale mouse grab after starting a window drag, so a second drag does not require an extra click
* clarify that the maximized-only drag option restores the window when it is dragged

#### Version 0.9.1

* fix the dropdown menu sometimes not opening when maximize/restore on double click or wheel is enabled
* explicitly center menu text vertically
* update authors and repository information

#### Version 0.9.0

* Plasma 6 / KF6 / Qt6 port
* Wayland support through the Plasma 6 TaskManager QML module
* per-screen last active window tracking: every screen keeps showing its own menu
* option to restrict the menu to the globally active window
* removed Latte Dock specific integration and X11-only code paths

#### Version 0.8.0

* use applet geometry to accept mouse events when inside latte docks and panels
* show menu only after the previous one has already become hidden

#### Version 0.7.1

* do not show any appmenu on empty and inactive screens
* improve compact button spacing
* show proper popup menu for vertical panels

#### Version 0.7.0

* fix occasional crash when menu is hiding
* fixes when present in plasma panels
* position menus relevant to screen edge
* add filter for maximized windows
* apply filters properly for compact button scenario
* respect Fitt's law for floating latte panels
* position menus relevant to entire screen geometry
* add option to enable unity behavior in neighbour window title applets
* fixes for unity behavior in latte panels

#### Version 0.6.0

* new option to support color schemes for menus. For Latte a new option to colorize the menus based on the current window color scheme is already present.
* release menu item hovering when not needed any more
* new option to maximize/restore active window when used in plasma panels [@Taras Fomin]

#### Version 0.5.1

* fix buttons vertical positioning. Previously there were cases that the buttons had 1px. difference with the surrounding applets

#### Version 0.5.0

* show app menus also for inactive windows in multi-screen environment through Latte WindowsTracking v0.9 interface
* improve appearance when in Latte edit mode
* use new Latte Communicator API for v0.9

#### Version 0.4.2

* fix a serious crash for some systems when the user was clicking the menu items Plasma or Latte was crashing
* various improvements for Unity style behavior
* fix behavior with Latte git version dragging/maximizing/restoring active window from panel empty areas
* dont register the global menu service under wayland in order for windows to keep their global menus in their windows
* fix warnings on startup


#### Version 0.4.1

* fix not showing menu items for all applications
* fix RTL menu items alignment

#### Version 0.4

* provide a Unity behavior option when used with Window Title v0.4 in latest Latte master
* support horizontal scrolling
* improve screen filtering

#### Version 0.3

* add an option in order to set spacing between menu items
* dont crash under wayland
* in edit mode show a menu sample in order to not show an empty space
* option to always fill maximum available space
* avoid empty QMenu (upstream plasma fix)
* reduce menu items spacing
* support new Latte Communicator mechanism

#### Version 0.2

* Scroll menu support when the menu is too big
* Option to show menus only from active/main windows
* support Latte painting for single button presentation
* dont hide menu when Latte is in editing mode (needs Latte>=0.9)
* show shortcuts properly when Alt is pressed

#### Version 0.1

* Minimize-state aware
* Multi-Screen aware
* Support Latte new painting
* based totally on official plasma appmenu applet in order to improve maintainability and code exchange
