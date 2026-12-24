/*
 * Copyright 2018 Michail Vourlakos <mvourlakos@gmail.com>
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation; either version 2 of
 * the License, or (at your option) any later version.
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

import Qt5Compat.GraphicalEffects

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.private.keyboardindicator as KeyboardIndicator
import org.kde.kirigami as Kirigami

import "../code/util.js" as Util

Item {
    id: buttonItem

    property int buttonIndex: -1
    property string text: ""
    property string icon: ""

    property bool inFullView: false
    property Item menuButtonGrid: null

    //! HACK: in order to identify containsMouse correctly at all cases,
    //! best way to reproduce the issue is in Unity mode that many buttons
    //! thought that they containMouse even though they did not
    property bool containsMouse: {
        if (inFullView) {
            if (Plasmoid.currentIndex > -1) {
                return Plasmoid.currentIndex === buttonIndex;
            }

            return (buttonIndex > -1) && menuButtonGrid && (menuButtonGrid.currentIndex === buttonIndex);
        }

        return buttonMouseArea.containsMouse;
    }

    readonly property bool menuOpened: Plasmoid.currentIndex === buttonIndex
    readonly property int shadow: 3

    readonly property int implicitWidth: {
        if (itemLoader.item) {
            if (buttonItem.text !== "") {
                return itemLoader.item.implicitWidth + Plasmoid.configuration.spacing * 2 + 2 * shadow;
            } else {
                return itemLoader.item.implicitWidth + Kirigami.Units.smallSpacing * 2 + 2 * shadow;
            }
        }

        return 0;
    }

    readonly property int implicitHeight: {
        if (itemLoader.item) {
            if (buttonItem.text !== "") {
                return itemLoader.item.implicitHeight + Kirigami.Units.smallSpacing * 2 + 2 * shadow;
            } else {
                return itemLoader.item.implicitHeight + Kirigami.Units.smallSpacing * 2 + 2 * shadow;
            }
        }

        return 0;
    }

    property int screenEdgeMargin: 0
    property int thicknessPadding: 1

    readonly property int edge: screenEdgeMargin + thicknessPadding

    signal clicked
    signal scrolledUp(int step)
    signal scrolledDown(int step)

    KeyboardIndicator.KeyState {
        id: altState
        key: Qt.Key_Alt
    }

    onMenuOpenedChanged: {
        if (menuOpened && menuButtonGrid) {
            menuButtonGrid.currentIndex = buttonIndex;
        }
    }

    Item {
        id: edgeRelevantLocatedItem
        width: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? length : thickness
        height: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? thickness : length

        readonly property int length: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? parent.width : parent.height
        readonly property int thickness: (Plasmoid.formFactor === PlasmaCore.Types.Horizontal ? parent.height : parent.width) - screenEdgeMargin - 2 * thicknessPadding

        Rectangle {
            id: button
            anchors.fill: parent
            anchors.topMargin: 1
            anchors.bottomMargin: 1
            anchors.leftMargin: buttonItem.shadow
            anchors.rightMargin: buttonItem.shadow

            radius: buttonItem.shadow

            color: {
                if (menuOpened) {
                    return PlasmaCore.Theme.highlightColor;
                } else if (buttonItem.containsMouse) {
                    return PlasmaCore.Theme.buttonBackgroundColor;
                } else {
                    return "transparent";
                }
            }

            layer.enabled: menuOpened || buttonItem.containsMouse
            layer.effect: DropShadow {
                radius: buttonItem.shadow
                samples: 2 * radius
                color: "#ff151515"
            }
        }

        Loader {
            id: itemLoader
            anchors.fill: parent

            active: buttonItem.text !== "" || buttonItem.icon !== ""
            sourceComponent: buttonItem.text !== "" ? labelComponent : iconComponent
        }

        states: [
            ///Top
            State {
                name: "top"
                when: (Plasmoid.location === PlasmaCore.Types.TopEdge)
                AnchorChanges {
                    target: edgeRelevantLocatedItem
                    anchors { top: parent.top; bottom: undefined; left: parent.left; right: undefined; }
                }
                PropertyChanges {
                    target: edgeRelevantLocatedItem
                    anchors { leftMargin: 0; rightMargin: 0; topMargin: buttonItem.edge; bottomMargin: 0; }
                }
            },
            ///Left
            State {
                name: "left"
                when: (Plasmoid.location === PlasmaCore.Types.LeftEdge)
                AnchorChanges {
                    target: edgeRelevantLocatedItem
                    anchors { top: parent.top; bottom: undefined; left: parent.left; right: undefined; }
                }
                PropertyChanges {
                    target: edgeRelevantLocatedItem
                    anchors { leftMargin: buttonItem.edge; rightMargin: 0; topMargin: 0; bottomMargin: 0; }
                }
            },
            ///Right
            State {
                name: "right"
                when: (Plasmoid.location === PlasmaCore.Types.RightEdge)
                AnchorChanges {
                    target: edgeRelevantLocatedItem
                    anchors { top: parent.top; bottom: undefined; left: undefined; right: parent.right; }
                }
                PropertyChanges {
                    target: edgeRelevantLocatedItem
                    anchors { leftMargin: 0; rightMargin: buttonItem.edge; topMargin: 0; bottomMargin: 0; }
                }
            },
            ///Default-Bottom
            State {
                name: "defaultbottom"
                when: (Plasmoid.location !== PlasmaCore.Types.TopEdge)
                      && (Plasmoid.location !== PlasmaCore.Types.LeftEdge)
                      && (Plasmoid.location !== PlasmaCore.Types.RightEdge)
                AnchorChanges {
                    target: edgeRelevantLocatedItem
                    anchors { top: undefined; bottom: parent.bottom; left: parent.left; right: undefined; }
                }
                PropertyChanges {
                    target: edgeRelevantLocatedItem
                    anchors { leftMargin: 0; rightMargin: 0; topMargin: 0; bottomMargin: buttonItem.edge; }
                }
            }
        ]
    }

    // QMenu opens on press, so we replicate that here.
    MouseArea {
        id: buttonMouseArea
        anchors.fill: parent
        hoverEnabled: true

        onPressed: {
            buttonItem.clicked();
        }

        onWheel: function(wheel) {
            var delta = 0;

            if (wheel.angleDelta.y >= 0 && wheel.angleDelta.x >= 0) {
                delta = Math.max(wheel.angleDelta.y, wheel.angleDelta.x);
            } else {
                delta = Math.min(wheel.angleDelta.y, wheel.angleDelta.x);
            }

            var angle = delta / 8;

            if (angle > 10) {
                buttonItem.scrolledUp(buttonItem.implicitWidth);
            } else if (angle < -10) {
                buttonItem.scrolledDown(buttonItem.implicitWidth);
            }
        }

        //! HACK: in order to identify containsMouse correctly at all cases,
        //! best way to reproduce the issue is in Unity mode that many buttons
        //! thought that they containMouse even though they did not
        onEntered: {
            if (inFullView && menuButtonGrid) {
                menuButtonGrid.currentIndex = buttonIndex;
            }
        }

        //! HACK: in order to identify containsMouse correctly at all cases,
        //! best way to reproduce the issue is in Unity mode that many buttons
        //! thought that they containMouse even though they did not
        onExited: {
            if (inFullView && menuButtonGrid && menuButtonGrid.currentIndex === buttonIndex) {
                menuButtonGrid.currentIndex = -1;
            }
        }
    }

    //! Components

    Component {
        id: labelComponent

        PlasmaComponents3.Label {
            id: buttonLbl
            anchors.fill: parent

            textFormat: Text.StyledText
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            text: {
                var labelText = buttonItem.text;

                if (!altState.pressed) {
                    // StyleHelpers.removeMnemonics
                    labelText = labelText.replace(/([^&]*)&(.)([^&]*)/g, function (match, p1, p2, p3) {
                        return p1.concat(p2, p3);
                    });
                }

                return Util.stylizeEscapedMnemonics(Util.toHtmlEscaped(labelText));
            }

            color: {
                if (buttonItem.menuOpened) {
                    return PlasmaCore.Theme.highlightedTextColor;
                } else if (buttonItem.containsMouse) {
                    return PlasmaCore.Theme.buttonTextColor;
                } else {
                    return PlasmaCore.Theme.textColor;
                }
            }
        }
    }

    Component {
        id: iconComponent

        Kirigami.Icon {
            anchors.centerIn: parent
            width: edgeRelevantLocatedItem.thickness
            height: edgeRelevantLocatedItem.thickness
            implicitWidth: Kirigami.Units.iconSizes.smallMedium
            implicitHeight: Kirigami.Units.iconSizes.smallMedium
            enabled: buttonItem.enabled
            source: buttonItem.icon

            color: {
                if (buttonItem.menuOpened) {
                    return PlasmaCore.Theme.highlightedTextColor;
                } else if (buttonItem.containsMouse) {
                    return PlasmaCore.Theme.buttonTextColor;
                } else {
                    return PlasmaCore.Theme.textColor;
                }
            }
        }
    }
}
