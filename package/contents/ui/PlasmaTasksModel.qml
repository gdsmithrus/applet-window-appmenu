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

import org.kde.plasma.plasmoid
import org.kde.taskmanager as TaskManager

Item {
    id: plasmaTasksItem

    property bool filterByScreen: true
    property rect screenGeometry: plasmoid.containment.screenGeometry

    readonly property bool existsWindowActive: lastActiveTaskItem !== null && lastActiveTaskItem.isWindow && lastActiveTaskItem.isActive
    readonly property bool existsWindowShown: lastActiveTaskItem !== null && lastActiveTaskItem.isWindow && !lastActiveTaskItem.isMinimized

    property Item lastActiveTaskItem: null

    function chooseFallbackTask() {
        if (lastActiveTaskItem) {
            return;
        }

        for (let i = 0; i < tasksRepeater.count; ++i) {
            const item = tasksRepeater.itemAt(i);
            if (item && item.isWindow) {
                lastActiveTaskItem = item;
                return;
            }
        }
    }

    function taskDestroyed(task) {
        if (lastActiveTaskItem === task) {
            lastActiveTaskItem = null;
            Qt.callLater(plasmaTasksItem.chooseFallbackTask);
        }
    }

    Component.onCompleted: chooseFallbackTask()

    // To get current activity name
    TaskManager.ActivityInfo {
        id: activityInfo
    }

    // To get virtual desktop name
    TaskManager.VirtualDesktopInfo {
        id: virtualDesktopInfo
    }

    TaskManager.TasksModel {
        id: tasksModel

        sortMode: TaskManager.TasksModel.SortLastActivated
        groupMode: TaskManager.TasksModel.GroupDisabled
        screenGeometry: plasmaTasksItem.screenGeometry
        activity: activityInfo.currentActivity
        virtualDesktop: virtualDesktopInfo.currentDesktop

        filterByScreen: plasmaTasksItem.filterByScreen
        filterByVirtualDesktop: true
        filterByActivity: true
    }

    Repeater {
        id: tasksRepeater

        model: DelegateModel {
            model: tasksModel

            delegate: Item {
                id: task

                readonly property string title: display
                readonly property bool isWindow: IsWindow === true
                readonly property bool isMinimized: IsMinimized === true
                readonly property bool isMaximized: IsMaximized === true
                readonly property bool isActive: IsActive === true
                readonly property bool isOnAllDesktops: IsOnAllVirtualDesktops === true
                readonly property bool isKeepAbove: IsKeepAbove === true
                readonly property bool isClosable: IsClosable === true
                readonly property bool isMinimizable: IsMinimizable === true
                readonly property bool isMaximizable: IsMaximizable === true
                readonly property bool isVirtualDesktopsChangeable: IsVirtualDesktopsChangeable === true

                // These roles are used to show the menu of the last active window on
                // this screen, even when another screen currently has the focus.
                readonly property string applicationMenuServiceName: ApplicationMenuServiceName
                readonly property string applicationMenuObjectPath: ApplicationMenuObjectPath

                Component.onCompleted: {
                    if (isActive) {
                        plasmaTasksItem.lastActiveTaskItem = task;
                    }
                }

                onIsActiveChanged: {
                    if (isActive) {
                        plasmaTasksItem.lastActiveTaskItem = task;
                    }
                }

                Component.onDestruction: plasmaTasksItem.taskDestroyed(task)

                function modelIndex() {
                    return tasksModel.makeModelIndex(index);
                }

                function toggleMaximized() {
                    tasksModel.requestToggleMaximized(modelIndex());
                }

                function toggleMinimized() {
                    tasksModel.requestToggleMinimized(modelIndex());
                }

                function toggleClose() {
                    tasksModel.requestClose(modelIndex());
                }

                function togglePinToAllDesktops() {
                    tasksModel.requestVirtualDesktops(modelIndex(), isOnAllDesktops ? [virtualDesktopInfo.currentDesktop] : []);
                }

                function toggleKeepAbove() {
                    tasksModel.requestToggleKeepAbove(modelIndex());
                }
            }
        }

        onCountChanged: {
            if (!plasmaTasksItem.lastActiveTaskItem) {
                plasmaTasksItem.chooseFallbackTask();
            }
        }
    }

    function toggleMaximized() {
        if (lastActiveTaskItem) {
            lastActiveTaskItem.toggleMaximized();
        }
    }

    function toggleMinimized() {
        if (lastActiveTaskItem) {
            lastActiveTaskItem.toggleMinimized();
        }
    }

    function toggleClose() {
        if (lastActiveTaskItem) {
            lastActiveTaskItem.toggleClose();
        }
    }

    function togglePinToAllDesktops() {
        if (lastActiveTaskItem) {
            lastActiveTaskItem.togglePinToAllDesktops();
        }
    }

    function toggleKeepAbove() {
        if (lastActiveTaskItem) {
            lastActiveTaskItem.toggleKeepAbove();
        }
    }

    function startMove() {
        if (lastActiveTaskItem && lastActiveTaskItem.isWindow) {
            tasksModel.requestMove(lastActiveTaskItem.modelIndex());
        }
    }
}
