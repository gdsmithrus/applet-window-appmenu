/*
 * Copyright 2018 Michail Vourlakos <mvourlakos@gmail.com>
 *
 * This file is part of applet-window-buttons
 *
 * Latte-Dock is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation; either version 2 of
 * the License, or (at your option) any later version.
 *
 * Latte-Dock is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components 3.0 as PlasmaComponents3

ComboBox {
    id: combobox

    property string selectedScheme: ""

    textRole: "display"
    valueRole: "file"

    delegate: ItemDelegate {
        id: schemeDelegate

        width: combobox.width

        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing

            Rectangle {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                width: Kirigami.Units.iconSizes.small
                height: width
                color: model.backgroundColor
                border.width: 1
                border.color: Kirigami.Theme.textColor
                opacity: (model.file === "_default_" || model.file === "_current_") ? 0 : 1

                Rectangle {
                    anchors.horizontalCenter: parent.right
                    anchors.verticalCenter: parent.bottom
                    width: parent.width
                    height: parent.height
                    color: model.textColor
                    border.width: parent.border.width
                    border.color: parent.border.color
                }
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: model.display
                color: schemeDelegate.highlighted ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
                elide: Text.ElideRight
            }
        }

        highlighted: combobox.highlightedIndex === index

        onClicked: {
            combobox.currentIndex = index;
            combobox.selectedScheme = model.file;
            combobox.popup.close();
        }
    }

    onActivated: {
        if (currentValue !== undefined) {
            selectedScheme = currentValue;
        }
    }

    Connections {
        target: combobox.popup

        function onClosed() {
            combobox.forceActiveFocus();
        }
    }
}
