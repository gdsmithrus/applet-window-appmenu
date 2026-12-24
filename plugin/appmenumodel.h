/*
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

#pragma once

#include <QAbstractListModel>
#include <QPointer>
#include <QString>

#include <memory>

#include <qqmlregistration.h>

class QAction;
class QDBusServiceWatcher;
class QMenu;
class KDBusMenuImporter;

class AppMenuModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(bool menuAvailable READ menuAvailable WRITE setMenuAvailable NOTIFY menuAvailableChanged)
    Q_PROPERTY(bool visible READ visible NOTIFY visibleChanged)

    Q_PROPERTY(QString serviceName READ serviceName WRITE setServiceName NOTIFY serviceNameChanged)
    Q_PROPERTY(QString menuObjectPath READ menuObjectPath WRITE setMenuObjectPath NOTIFY menuObjectPathChanged)

public:
    explicit AppMenuModel(QObject *parent = nullptr);
    ~AppMenuModel() override;

    enum AppMenuRole {
        MenuRole = Qt::UserRole + 1,
        ActionRole
    };

    QVariant data(const QModelIndex &index, int role) const override;
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QHash<int, QByteArray> roleNames() const override;

    bool menuAvailable() const;
    void setMenuAvailable(bool set);

    bool visible() const;

    QString serviceName() const;
    void setServiceName(const QString &serviceName);

    QString menuObjectPath() const;
    void setMenuObjectPath(const QString &menuObjectPath);

Q_SIGNALS:
    void requestActivateIndex(int index);

    void menuAvailableChanged();
    void modelNeedsUpdate();
    void visibleChanged();
    void serviceNameChanged();
    void menuObjectPathChanged();

private Q_SLOTS:
    void setVisible(bool visible);
    void update();
    void updateApplicationMenuFromProperties();

private:
    void scheduleMenuUpdate();
    void updateApplicationMenu(const QString &serviceName, const QString &menuObjectPath);

    bool m_menuAvailable{false};
    bool m_visible{false};
    bool m_updatePending{false};
    bool m_menuUpdateScheduled{false};

    QPointer<QMenu> m_menu;

    QDBusServiceWatcher *m_serviceWatcher{nullptr};

    QString m_serviceName;
    QString m_menuObjectPath;

    QString m_loadedServiceName;
    QString m_loadedMenuObjectPath;

    std::unique_ptr<KDBusMenuImporter> m_importer;
};
