/********************************************************************
 * Copyright 2016 Chinmoy Ranjan Pradhan <chinmoyrp65@gmail.com>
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
 **********************************************************************/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import org.kde.private.windowAppMenu as AppMenuPrivate

KCM.SimpleKCM {
    id: configGeneral

    property alias cfg_compactView: compactViewRadioButton.checked
    property alias cfg_fillWidth: fillWidthChk.checked
    property alias cfg_moveWindowOnDrag: moveWindowOnDragChk.checked
    property alias cfg_moveOnlyMaximized: moveOnlyMaximizedChk.checked
    property alias cfg_onlyActiveWindow: onlyActiveWindowChk.checked
    property alias cfg_filterByMaximized: maximizedChk.checked
    property alias cfg_spacing: spacingSlider.value
    property alias cfg_selectedScheme: colorsCmbBox.selectedScheme
    property alias cfg_toggleMaximizedOnDoubleClick: toggleMaximizedChk.checked
    property alias cfg_toggleMaximizedOnMouseWheel: toggleMouseWheelMaximizedChk.checked

    AppMenuPrivate.SchemesModel {
        id: schemesModel
    }

    Component.onCompleted: {
        const scheme = plasmoid.configuration.selectedScheme;
        colorsCmbBox.selectedScheme = scheme;
        colorsCmbBox.currentIndex = Math.max(0, schemesModel.indexOf(scheme));
    }

    Kirigami.FormLayout {
        ColumnLayout {
            Kirigami.FormData.label: i18n("Buttons:")

            ButtonGroup {
                id: viewGroup
            }

            RadioButton {
                id: fullViewRadioButton
                text: i18n("Show full application menu")
                checked: !compactViewRadioButton.checked
                ButtonGroup.group: viewGroup
            }

            RadioButton {
                id: compactViewRadioButton
                text: i18n("Use single button for application menu")
                ButtonGroup.group: viewGroup
            }
        }

        ColorsComboBox {
            id: colorsCmbBox

            Kirigami.FormData.label: i18n("Menu Colors:")
            model: schemesModel
            Layout.minimumWidth: Kirigami.Units.gridUnit * 15
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Spacing:")
            enabled: !compactViewRadioButton.checked

            Slider {
                id: spacingSlider
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: 0
                to: 36
                stepSize: 1
            }

            Label {
                text: spacingSlider.value + " " + i18n("px.")
            }
        }

        ColumnLayout {
            Kirigami.FormData.label: i18n("Behavior:")
            enabled: !compactViewRadioButton.checked

            CheckBox {
                id: fillWidthChk
                text: i18n("Always use maximum available width")
            }

            CheckBox {
                id: moveWindowOnDragChk
                text: i18n("Move active window by dragging the empty applet area")
                enabled: fillWidthChk.checked
            }

            CheckBox {
                id: moveOnlyMaximizedChk
                text: i18n("Only when the active window is maximized (restored when dragged)")
                enabled: fillWidthChk.checked && moveWindowOnDragChk.checked
                Layout.leftMargin: Kirigami.Units.gridUnit
            }

            CheckBox {
                id: toggleMaximizedChk
                text: i18n("Maximize/restore active window on double click")
                enabled: fillWidthChk.checked
            }

            CheckBox {
                id: toggleMouseWheelMaximizedChk
                text: i18n("Maximize/restore active window on mouse wheel up/down")
                enabled: fillWidthChk.checked
            }
        }

        ColumnLayout {
            Kirigami.FormData.label: i18n("Filters:")

            CheckBox {
                id: onlyActiveWindowChk
                text: i18n("Only show menu from the globally active window")
            }

            CheckBox {
                id: maximizedChk
                text: i18n("Show only menus from maximized windows")
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: i18n("When \"Only show menu from the globally active window\" is disabled, every screen keeps showing the menu of the last active window on that screen.")
            opacity: 0.8
        }
    }
}
