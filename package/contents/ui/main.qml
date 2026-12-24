/*
 * Copyright 2013  Heena Mahour <heena393@gmail.com>
 * Copyright 2013 Sebastian Kügler <sebas@kde.org>
 * Copyright 2016 Kai Uwe Broulik <kde@privat.broulik.de>
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation; either version 2 of
 * the License or (at your option) version 3 or any later version
 * accepted by the membership of KDE e.V. (or its successor approved
 * by the membership of KDE e.V.), which shall act as a proxy
 * defined in Section 14 of version 3 of the license.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick
import QtQuick.Layouts
import QtQml

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.private.windowAppMenu as AppMenuPrivate

PlasmoidItem {
    id: root

    readonly property bool vertical: plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool inFullView: !plasmoid.configuration.compactView && (plasmoid.formFactor === PlasmaCore.Types.Horizontal || plasmoid.formFactor === PlasmaCore.Types.Application)
    readonly property bool inEditMode: plasmoid.userConfiguring

    readonly property bool menuAvailable: appMenuModel.menuAvailable
    readonly property string currentScheme: plasmoid.configuration.selectedScheme
    readonly property bool onlyActiveWindow: plasmoid.configuration.onlyActiveWindow
    readonly property bool moveWindowOnDrag: plasmoid.configuration.moveWindowOnDrag
    readonly property bool moveOnlyMaximized: plasmoid.configuration.moveOnlyMaximized

    readonly property bool existsWindowActive: windowInfoLoader.item && windowInfoLoader.item.existsWindowActive
    readonly property bool existsWindowShown: windowInfoLoader.item && windowInfoLoader.item.existsWindowShown
    readonly property Item lastActiveTaskItem: windowInfoLoader.item ? windowInfoLoader.item.lastActiveTaskItem : null

    readonly property bool isLastActiveWindowMaximized: lastActiveTaskItem && existsWindowShown && lastActiveTaskItem.isMaximized
    readonly property bool menuWindowAllowed: existsWindowShown
                                                && (!onlyActiveWindow || existsWindowActive)
                                                && (!plasmoid.configuration.filterByMaximized || isLastActiveWindowMaximized)

    readonly property bool ignoreWindow: {
        if (!existsWindowShown) {
            return true;
        }

        if (onlyActiveWindow && !existsWindowActive) {
            return true;
        }

        if (plasmoid.configuration.filterByMaximized && !isLastActiveWindowMaximized) {
            return true;
        }

        return false;
    }

    readonly property bool isMenuAccepted: appMenuModel.visible && appMenuModel.menuAvailable && !ignoreWindow

    preferredRepresentation: inFullView ? fullRepresentation : compactRepresentation

    Plasmoid.constraintHints: Plasmoid.CanFillArea

    onInFullViewChanged: Plasmoid.view = inFullView ? 0 : 1

    Component.onCompleted: {
        Plasmoid.view = inFullView ? 0 : 1;
    }

    Loader {
        id: windowInfoLoader

        sourceComponent: plasmaTasksModel

        Component {
            id: plasmaTasksModel

            PlasmaTasksModel {
                screenGeometry: root.screenGeometry
            }
        }
    }

    Binding {
        target: plasmoid
        property: "menuColorScheme"

        value: {
            if (root.currentScheme === "_default_" || root.currentScheme === "_current_") {
                return "";
            }

            return root.currentScheme;
        }

        restoreMode: Binding.RestoreNone
    }

    AppMenuPrivate.AppMenuModel {
        id: appMenuModel

        // Each applet instance tracks the last active window on its own screen.
        // This is what keeps the menus of two different screens visible at the
        // same time, even when only one screen currently has the focus.
        serviceName: root.menuWindowAllowed && root.lastActiveTaskItem ? root.lastActiveTaskItem.applicationMenuServiceName : ""
        menuObjectPath: root.menuWindowAllowed && root.lastActiveTaskItem ? root.lastActiveTaskItem.applicationMenuObjectPath : ""

        onRequestActivateIndex: Plasmoid.requestActivateIndex(index)

        Component.onCompleted: {
            Plasmoid.model = appMenuModel;
        }
    }

    compactRepresentation: Item {
        id: compactLayout

        anchors.fill: parent

        implicitWidth: compactButton.implicitWidth
        implicitHeight: compactButton.implicitHeight

        Layout.minimumWidth: compactButton.implicitWidth
        Layout.minimumHeight: compactButton.implicitHeight
        Layout.preferredWidth: root.vertical ? -1 : compactButton.implicitWidth
        Layout.preferredHeight: root.vertical ? compactButton.implicitHeight : -1
        Layout.maximumWidth: compactButton.implicitWidth
        Layout.maximumHeight: compactButton.implicitHeight

        Plasmoid.status: {
            if (root.menuAvailable && Plasmoid.currentIndex === 0) {
                return PlasmaCore.Types.NeedsAttentionStatus;
            } else if (root.menuAvailable && appMenuModel.visible) {
                return PlasmaCore.Types.ActiveStatus;
            }

            return PlasmaCore.Types.PassiveStatus;
        }

        PaintedToolButton {
            id: compactButton

            anchors.fill: parent

            buttonIndex: 0
            icon: "application-menu"
            text: ""
            inFullView: false
            enabled: root.isMenuAccepted

            onClicked: {
                if (root.isMenuAccepted) {
                    Plasmoid.trigger(this, buttonIndex);
                }
            }
        }

        Connections {
            target: Plasmoid

            function onRequestActivateIndex(index) {
                if (!root.inFullView && index === 0) {
                    compactButton.clicked();
                }
            }
        }
    }

    fullRepresentation: Item {
        id: fullLayout

        anchors.fill: parent

        Layout.fillWidth: root.inFullView && plasmoid.configuration.fillWidth && !root.inEditMode
        Layout.fillHeight: true
        Layout.minimumWidth: plasmoid.configuration.fillWidth && !root.inEditMode ? 0 : buttonGrid.width
        Layout.preferredWidth: buttonGrid.width
        Layout.maximumWidth: plasmoid.configuration.fillWidth && !root.inEditMode ? Infinity : buttonGrid.width
        Layout.minimumHeight: 0
        Layout.preferredHeight: -1
        Layout.maximumHeight: Infinity

        Plasmoid.status: status

        readonly property int status: {
            if (root.menuAvailable) {
                if (Plasmoid.currentIndex > -1 && buttonRepeater.count > 0) {
                    return PlasmaCore.Types.NeedsAttentionStatus;
                } else if (buttonRepeater.count > 0) {
                    return PlasmaCore.Types.ActiveStatus;
                } else if (!plasmoid.configuration.fillWidth) {
                    return PlasmaCore.Types.HiddenStatus;
                }
            } else if (!root.inEditMode && !plasmoid.configuration.fillWidth) {
                return PlasmaCore.Types.HiddenStatus;
            }

            return PlasmaCore.Types.PassiveStatus;
        }

        Binding {
            target: plasmoid
            property: "buttonGrid"
            value: buttonGrid
            restoreMode: Binding.RestoreNone
        }

        Connections {
            target: Plasmoid

            function onRequestActivateIndex(index) {
                if (!root.inFullView) {
                    return;
                }

                const button = buttonRepeater.itemAt(index);
                if (button) {
                    button.clicked();
                }
            }
        }

        MouseArea {
            id: fullViewBackMousearea

            anchors.left: gridFlickable.right
            width: visible ? parent.width - gridFlickable.width : 0
            height: parent.height - 1
            visible: root.inFullView && fullLayout.status !== PlasmaCore.Types.HiddenStatus
                     && plasmoid.configuration.fillWidth && buttonRepeater.count > 0
            hoverEnabled: true
            propagateComposedEvents: true

            onPressed: function(mouse) {
                mouse.accepted = false;
            }

            onReleased: function(mouse) {
                mouse.accepted = false;
            }
        }

        // Support maximize/restore of the active window from the empty panel area.
        // This MouseArea is intentionally placed before MenuFlickable so that it
        // can never steal clicks from the menu buttons themselves.
        MouseArea {
            id: maximizeArea

            x: gridFlickable.width
            y: 0
            width: Math.max(0, fullLayout.width - x)
            height: fullLayout.height
            enabled: plasmoid.configuration.fillWidth
                     && (plasmoid.configuration.toggleMaximizedOnDoubleClick
                         || plasmoid.configuration.toggleMaximizedOnMouseWheel
                         || root.moveWindowOnDrag)
                     && !root.inEditMode

            property point dragStart: Qt.point(0, 0)
            property bool dragged: false

            Timer {
                id: releaseMouseGrabTimer
                interval: 50
                repeat: false
                onTriggered: Plasmoid.releaseMouseGrab(maximizeArea)
            }

            onPressed: function(mouse) {
                dragStart = Qt.point(mouse.x, mouse.y);
                dragged = false;
                releaseMouseGrabTimer.stop();
            }

            onPositionChanged: function(mouse) {
                if (!pressed || dragged || !root.moveWindowOnDrag) {
                    return;
                }

                if (root.moveOnlyMaximized && !root.isLastActiveWindowMaximized) {
                    return;
                }

                const distance = Math.max(Math.abs(mouse.x - dragStart.x), Math.abs(mouse.y - dragStart.y));
                if (distance < 4) {
                    return;
                }

                dragged = true;
                if (windowInfoLoader.item) {
                    windowInfoLoader.item.startMove();
                    // KWin takes over the pointer for the interactive move. The
                    // QML MouseArea would otherwise stay in "pressed" state and
                    // swallow the first click of the next drag attempt.
                    releaseMouseGrabTimer.start();
                }
            }

            onDoubleClicked: {
                if (dragged) {
                    return;
                }

                if (plasmoid.configuration.toggleMaximizedOnDoubleClick && windowInfoLoader.item) {
                    windowInfoLoader.item.toggleMaximized();
                }
            }

            onWheel: function(wheel) {
                if (!plasmoid.configuration.toggleMaximizedOnMouseWheel || !windowInfoLoader.item) {
                    return;
                }

                const isMaximized = root.isLastActiveWindowMaximized;
                if ((wheel.angleDelta.y > 0 && !isMaximized) || (wheel.angleDelta.y < 0 && isMaximized)) {
                    windowInfoLoader.item.toggleMaximized();
                }
            }
        }

        MenuFlickable {
            id: gridFlickable

            width: parent.width < contentWidth && !root.inEditMode ? parent.width : contentWidth
            height: parent.height
            contentWidth: buttonGrid.width
            contentHeight: buttonGrid.height

            GridLayout {
                id: buttonGrid

                width: implicitWidth
                height: implicitHeight
                columns: Math.max(1, buttonRepeater.count)
                flow: GridLayout.LeftToRight
                rowSpacing: 0
                columnSpacing: 0

                property int currentIndex: -1

                onCurrentIndexChanged: {
                    if (currentIndex >= 0 && Plasmoid.menuIsShown) {
                        Plasmoid.requestActivateIndex(currentIndex);
                    }
                }

                readonly property bool containsMouse: {
                    if (currentIndex >= 0 || fullViewBackMousearea.containsMouse) {
                        return true;
                    }

                    for (var i = 0; i < buttonGrid.children.length; ++i) {
                        if (buttonGrid.children[i] && buttonGrid.children[i] !== buttonRepeater && buttonGrid.children[i].containsMouse) {
                            return true;
                        }
                    }

                    return false;
                }

                CustomLabel {
                    id: plasmoidTitleLbl

                    Layout.minimumWidth: implicitWidth
                    Layout.preferredWidth: Layout.minimumWidth

                    Layout.minimumHeight: fullLayout.height
                    Layout.preferredHeight: Layout.minimumHeight

                    visible: root.inEditMode && buttonRepeater.count === 0
                    text: plasmoid.title
                }

                Repeater {
                    id: buttonRepeater

                    model: root.isMenuAccepted ? appMenuModel : null

                    PaintedToolButton {
                        id: menuItem

                        Layout.minimumWidth: implicitWidth
                        Layout.preferredWidth: Layout.minimumWidth

                        Layout.minimumHeight: fullLayout.height
                        Layout.preferredHeight: Layout.minimumHeight

                        visible: activeMenu !== ""

                        buttonIndex: index
                        text: activeMenu
                        inFullView: true
                        menuButtonGrid: buttonGrid

                        onClicked: {
                            Plasmoid.trigger(this, index);
                        }

                        onScrolledUp: {
                            if (gridFlickable.contentsExceed) {
                                gridFlickable.decreaseX(step);
                            }
                        }

                        onScrolledDown: {
                            if (gridFlickable.contentsExceed) {
                                gridFlickable.increaseX(step);
                            }
                        }
                    }
                }
            }
        }

        FlickableIndicators {
            anchors.fill: parent

            leftIndicatorOpacity: gridFlickable.contentX / Math.max(1, gridFlickable.contentsExtraSpace);
            rightIndicatorOpacity: (gridFlickable.contentsExtraSpace - gridFlickable.contentX) / Math.max(1, gridFlickable.contentsExtraSpace);
        }
    }
}
