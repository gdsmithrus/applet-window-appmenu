/*
 * Copyright 2016 Kai Uwe Broulik <kde@privat.broulik.de>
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
 *
 */

#include "appmenumodel.h"

#include <dbusmenuimporter.h>

#include <QAction>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusServiceWatcher>
#include <QMenu>

#include <algorithm>

class KDBusMenuImporter : public DBusMenuImporter
{
public:
    KDBusMenuImporter(const QString &service, const QString &path, QObject *parent = nullptr)
        : DBusMenuImporter(service, path, parent)
    {
    }

protected:
    QIcon iconForName(const QString &name) override
    {
        return QIcon::fromTheme(name);
    }
};

AppMenuModel::AppMenuModel(QObject *parent)
    : QAbstractListModel(parent)
    , m_serviceWatcher(new QDBusServiceWatcher(this))
{
    connect(this, &AppMenuModel::modelNeedsUpdate, this, [this] {
        if (!m_updatePending) {
            m_updatePending = true;
            QMetaObject::invokeMethod(this, "update", Qt::QueuedConnection);
        }
    });

    m_serviceWatcher->setConnection(QDBusConnection::sessionBus());

    connect(m_serviceWatcher, &QDBusServiceWatcher::serviceUnregistered, this, [this](const QString &serviceName) {
        if (serviceName == m_serviceName) {
            m_loadedServiceName.clear();
            m_loadedMenuObjectPath.clear();
            m_importer.reset();
            m_menu.clear();
            setMenuAvailable(false);
            setVisible(false);
            Q_EMIT modelNeedsUpdate();
        }
    });

    connect(m_serviceWatcher, &QDBusServiceWatcher::serviceRegistered, this, [this](const QString &serviceName) {
        if (serviceName == m_serviceName) {
            m_loadedServiceName.clear();
            m_loadedMenuObjectPath.clear();
            scheduleMenuUpdate();
        }
    });
}

AppMenuModel::~AppMenuModel() = default;

bool AppMenuModel::menuAvailable() const
{
    return m_menuAvailable;
}

void AppMenuModel::setMenuAvailable(bool set)
{
    if (m_menuAvailable == set) {
        return;
    }

    m_menuAvailable = set;

    if (set) {
        setVisible(true);
    }

    Q_EMIT menuAvailableChanged();
}

bool AppMenuModel::visible() const
{
    return m_visible;
}

void AppMenuModel::setVisible(bool visible)
{
    if (m_visible == visible) {
        return;
    }

    m_visible = visible;
    Q_EMIT visibleChanged();
}

QString AppMenuModel::serviceName() const
{
    return m_serviceName;
}

void AppMenuModel::setServiceName(const QString &serviceName)
{
    if (m_serviceName == serviceName) {
        return;
    }

    m_serviceName = serviceName;
    Q_EMIT serviceNameChanged();
    scheduleMenuUpdate();
}

QString AppMenuModel::menuObjectPath() const
{
    return m_menuObjectPath;
}

void AppMenuModel::setMenuObjectPath(const QString &menuObjectPath)
{
    if (m_menuObjectPath == menuObjectPath) {
        return;
    }

    m_menuObjectPath = menuObjectPath;
    Q_EMIT menuObjectPathChanged();
    scheduleMenuUpdate();
}

void AppMenuModel::scheduleMenuUpdate()
{
    if (m_menuUpdateScheduled) {
        return;
    }

    m_menuUpdateScheduled = true;
    QMetaObject::invokeMethod(this, &AppMenuModel::updateApplicationMenuFromProperties, Qt::QueuedConnection);
}

void AppMenuModel::updateApplicationMenuFromProperties()
{
    m_menuUpdateScheduled = false;
    updateApplicationMenu(m_serviceName, m_menuObjectPath);
}

int AppMenuModel::rowCount(const QModelIndex &parent) const
{
    Q_UNUSED(parent);

    if (!m_menuAvailable || !m_menu) {
        return 0;
    }

    return m_menu->actions().count();
}

void AppMenuModel::update()
{
    beginResetModel();
    endResetModel();
    m_updatePending = false;
}

QHash<int, QByteArray> AppMenuModel::roleNames() const
{
    QHash<int, QByteArray> roleNames;
    roleNames[MenuRole] = QByteArrayLiteral("activeMenu");
    roleNames[ActionRole] = QByteArrayLiteral("activeActions");
    return roleNames;
}

QVariant AppMenuModel::data(const QModelIndex &index, int role) const
{
    if (!m_menuAvailable || !m_menu) {
        return QVariant();
    }

    if (!index.isValid()) {
        if (role == MenuRole) {
            return QString();
        } else if (role == ActionRole) {
            return QVariant::fromValue(m_menu->menuAction());
        }
        return QVariant();
    }

    const int row = index.row();
    const auto actions = m_menu->actions();

    if (row < 0 || row >= actions.count()) {
        return QVariant();
    }

    if (role == MenuRole) {
        return actions.at(row)->text();
    } else if (role == ActionRole) {
        return QVariant::fromValue(actions.at(row));
    }

    return QVariant();
}

void AppMenuModel::updateApplicationMenu(const QString &serviceName, const QString &menuObjectPath)
{
    if (m_loadedServiceName == serviceName && m_loadedMenuObjectPath == menuObjectPath) {
        if (m_importer) {
            QMetaObject::invokeMethod(m_importer.get(), "updateMenu", Qt::QueuedConnection);
        }
        return;
    }

    if (serviceName.isEmpty() || menuObjectPath.isEmpty()) {
        m_loadedServiceName.clear();
        m_loadedMenuObjectPath.clear();
        m_importer.reset();
        m_menu.clear();
        setMenuAvailable(false);
        setVisible(false);
        Q_EMIT modelNeedsUpdate();
        return;
    }

    m_loadedServiceName = serviceName;
    m_loadedMenuObjectPath = menuObjectPath;

    // Hide the old menu immediately; the new one becomes visible once loaded.
    setMenuAvailable(false);
    setVisible(true);

    m_serviceWatcher->setWatchedServices(QStringList({serviceName}));

    m_importer = std::make_unique<KDBusMenuImporter>(serviceName, menuObjectPath);
    QMetaObject::invokeMethod(m_importer.get(), "updateMenu", Qt::QueuedConnection);

    connect(m_importer.get(), &DBusMenuImporter::menuUpdated, this, [this](QMenu *menu) {
        m_menu = m_importer->menu();

        if (m_menu.isNull() || menu != m_menu) {
            return;
        }

        if (m_menu->actions().isEmpty()) {
            setMenuAvailable(false);
            setVisible(false);
            Q_EMIT modelNeedsUpdate();
            return;
        }

        // Cache first layer of submenus, which we will be popping up.
        const auto actions = m_menu->actions();
        for (QAction *action : actions) {
            connect(action, &QAction::changed, this, [this, action] {
                if (m_menuAvailable && m_menu) {
                    const int actionIdx = m_menu->actions().indexOf(action);
                    if (actionIdx > -1) {
                        const QModelIndex modelIdx = index(actionIdx, 0);
                        Q_EMIT dataChanged(modelIdx, modelIdx);
                    }
                }
            });

            connect(action, &QAction::destroyed, this, &AppMenuModel::modelNeedsUpdate);

            if (action->menu()) {
                m_importer->updateMenu(action->menu());
            }
        }

        setMenuAvailable(true);
        setVisible(true);
        Q_EMIT modelNeedsUpdate();
    });

    connect(m_importer.get(), &DBusMenuImporter::actionActivationRequested, this, [this](QAction *action) {
        if (!m_menuAvailable || !m_menu) {
            return;
        }

        const auto actions = m_menu->actions();
        const auto it = std::find(actions.cbegin(), actions.cend(), action);
        if (it != actions.cend()) {
            Q_EMIT requestActivateIndex(it - actions.cbegin());
        }
    });

    Q_EMIT modelNeedsUpdate();
}

#include "moc_appmenumodel.cpp"
