/*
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
 *
 */

#include "appmenuapplet.h"
#include "decorationpalette.h"
#include "../plugin/appmenumodel.h"

#include <QAction>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QKeyEvent>
#include <QMenu>
#include <QMouseEvent>
#include <QQuickItem>
#include <QQuickWindow>
#include <QScreen>
#include <QTimer>

#include <KPluginFactory>

int AppMenuApplet::s_refs = 0;

namespace
{
QString viewService()
{
    return QStringLiteral("org.kde.kappmenuview");
}

Qt::Edges edgeFromLocation(Plasma::Types::Location location)
{
    switch (location) {
    case Plasma::Types::TopEdge:
        return Qt::TopEdge;
    case Plasma::Types::BottomEdge:
        return Qt::BottomEdge;
    case Plasma::Types::LeftEdge:
        return Qt::LeftEdge;
    case Plasma::Types::RightEdge:
        return Qt::RightEdge;
    case Plasma::Types::Floating:
    case Plasma::Types::Desktop:
    case Plasma::Types::FullScreen:
        break;
    }
    return Qt::Edges();
}
}

AppMenuApplet::AppMenuApplet(QObject *parent, const KPluginMetaData &data, const QVariantList &args)
    : Plasma::Applet(parent, data, args)
{
    ++s_refs;

    // If we are the first applet, register the service.
    if (s_refs == 1) {
        QDBusConnection::sessionBus().interface()->registerService(viewService(),
                                                                   QDBusConnectionInterface::QueueService,
                                                                   QDBusConnectionInterface::DontAllowReplacement);
    }

    /* Register or unregister the service when the destroyed value of the applet
       changes and not in the destructor because when we "delete" an applet it
       only hides it for about a minute by setting its status to destroyed, so
       that a clean undo is possible. */
    connect(this, &Applet::destroyedChanged, this, [](bool destroyed) {
        if (destroyed) {
            if (--s_refs == 0) {
                QDBusConnection::sessionBus().interface()->unregisterService(viewService());
            }
        } else {
            if (++s_refs == 1) {
                QDBusConnection::sessionBus().interface()->registerService(viewService(),
                                                                           QDBusConnectionInterface::QueueService,
                                                                           QDBusConnectionInterface::DontAllowReplacement);
            }
        }
    });
}

AppMenuApplet::~AppMenuApplet() = default;

void AppMenuApplet::init()
{
}

bool AppMenuApplet::menuIsShown() const
{
    return m_currentMenu && m_menuVisible && m_currentMenu->isVisible();
}

QAbstractItemModel *AppMenuApplet::model() const
{
    return m_model;
}

void AppMenuApplet::setModel(QAbstractItemModel *model)
{
    if (m_model == model) {
        return;
    }

    if (m_model) {
        disconnect(m_model, nullptr, this, nullptr);
    }

    m_model = model;

    if (m_model) {
        connect(m_model, &QAbstractItemModel::modelReset, this, [this] {
            if (m_currentMenu && (!m_model || m_model->rowCount() == 0)) {
                m_currentMenu->hide();
            }
        });
    }

    Q_EMIT modelChanged();
}

int AppMenuApplet::view() const
{
    return m_viewType;
}

void AppMenuApplet::setView(int type)
{
    if (m_viewType != type) {
        m_viewType = type;
        Q_EMIT viewChanged();
    }
}

int AppMenuApplet::currentIndex() const
{
    return m_currentIndex;
}

void AppMenuApplet::setCurrentIndex(int currentIndex)
{
    if (m_currentIndex != currentIndex) {
        m_currentIndex = currentIndex;
        Q_EMIT currentIndexChanged();
    }
}

QString AppMenuApplet::menuColorScheme() const
{
    return m_menuColorScheme;
}

void AppMenuApplet::setMenuColorScheme(const QString &scheme)
{
    if (m_menuColorScheme == scheme) {
        return;
    }

    m_menuColorScheme = scheme;

    if (m_decorationPalette) {
        m_decorationPalette->deleteLater();
        m_decorationPalette = nullptr;
    }

    if (!m_menuColorScheme.isEmpty()) {
        m_decorationPalette = new DecorationPalette(scheme);
    }

    Q_EMIT menuColorSchemeChanged();
}

QQuickItem *AppMenuApplet::buttonGrid() const
{
    return m_buttonGrid;
}

void AppMenuApplet::setButtonGrid(QQuickItem *buttonGrid)
{
    if (m_buttonGrid != buttonGrid) {
        m_buttonGrid = buttonGrid;
        Q_EMIT buttonGridChanged();
    }
}

void AppMenuApplet::applyMenuPalette(QMenu *menu) const
{
    if (menu && m_decorationPalette) {
        menu->setPalette(m_decorationPalette->palette());
    }
}

QMenu *AppMenuApplet::createMenu(int idx) const
{
    QMenu *menu = nullptr;

    if (!m_model) {
        return nullptr;
    }

    if (view() == CompactView) {
        if (QAction *menuAction = m_model->data(QModelIndex(), AppMenuModel::ActionRole).value<QAction *>()) {
            menu = menuAction->menu();
        }
    } else if (view() == FullView) {
        const QModelIndex index = m_model->index(idx, 0);
        if (QAction *action = m_model->data(index, AppMenuModel::ActionRole).value<QAction *>()) {
            menu = action->menu();
        }
    }

    applyMenuPalette(menu);

    return menu;
}

void AppMenuApplet::releaseMouseGrab(QQuickItem *item)
{
    if (!item || !item->window()) {
        return;
    }

    QQuickItem *grabber = item->window()->mouseGrabberItem();
    if (grabber == item) {
        grabber->ungrabMouse();
    }
}

void AppMenuApplet::onMenuAboutToHide()
{
    if (m_currentMenu) {
        auto *menuAction = m_currentMenu->menuAction();
        if (menuAction) {
            menuAction->setMenu(m_sourceMenu);
        }
    }

    setCurrentIndex(-1);
    m_menuVisible = false;
    Q_EMIT menuIsShownChanged();

    if (m_buttonGrid) {
        m_buttonGrid->setProperty("currentIndex", -1);
    }
}

bool AppMenuApplet::inPanel() const
{
    return (location() == Plasma::Types::BottomEdge)
            || (location() == Plasma::Types::TopEdge)
            || (location() == Plasma::Types::LeftEdge)
            || (location() == Plasma::Types::RightEdge);
}

void AppMenuApplet::trigger(QQuickItem *ctx, int idx)
{
    if (m_currentIndex == idx && m_currentMenu && m_currentMenu->isVisible()) {
        return;
    }

    // The menu may have been closed without QMenu::aboutToHide being emitted
    // (for example when the active window or the model changed). Do not let a
    // stale index block the next popup.
    if (!m_currentMenu || !m_currentMenu->isVisible()) {
        m_menuVisible = false;
        if (m_currentIndex != -1) {
            setCurrentIndex(-1);
        }
    }

    if (!ctx || !ctx->window() || !ctx->window()->screen() || !m_model) {
        return;
    }

    QMenu *actionMenu = createMenu(idx);

    if (actionMenu) {
        // This is a workaround where Qt will fail to realize a mouse has been released.
        // This happens if a window which does not accept focus spawns a new window that
        // takes focus and X grab whilst the mouse is depressed.
        // https://bugreports.qt.io/browse/QTBUG-59044
        auto ungrabMouseHack = [ctx]() {
            if (ctx && ctx->window() && ctx->window()->mouseGrabberItem()) {
                ctx->window()->mouseGrabberItem()->ungrabMouse();
            }
        };

        if (view() == FullView) {
            if (!m_currentMenu) {
                m_currentMenu = new QMenu(qobject_cast<QWidget *>(actionMenu->parent()));
                connect(m_currentMenu, &QMenu::aboutToHide, this, &AppMenuApplet::onMenuAboutToHide, Qt::UniqueConnection);
                connect(m_currentMenu, &QObject::destroyed, this, [this] {
                    m_menuVisible = false;
                    setCurrentIndex(-1);
                });
            } else if (m_sourceMenu != actionMenu) {
                auto *menuAction = m_currentMenu->menuAction();
                for (QAction *action : m_currentMenu->actions()) {
                    m_currentMenu->removeAction(action);
                    m_sourceMenu->addAction(action);
                }
                menuAction->setMenu(m_sourceMenu);
            }

            m_sourceMenu = actionMenu;

            auto *menuAction = m_sourceMenu->menuAction();
            for (QAction *action : m_sourceMenu->actions()) {
                m_sourceMenu->removeAction(action);
                m_currentMenu->addAction(action);
            }
            menuAction->setMenu(m_currentMenu);
        } else {
            m_currentMenu = actionMenu;
            m_sourceMenu = actionMenu;
        }

        applyMenuPalette(m_currentMenu);

        QTimer::singleShot(0, ctx, ungrabMouseHack);

        const QRect &geo = ctx->window()->screen()->availableVirtualGeometry();

        QPoint pos = ctx->window()->mapToGlobal(ctx->mapToScene(QPointF()).toPoint());

        const Qt::Edges edges = edgeFromLocation(location());
        m_currentMenu->setProperty("_breeze_menu_seamless_edges", QVariant::fromValue(edges));

        if (location() == Plasma::Types::TopEdge) {
            pos.setY(pos.y() + qRound(ctx->height()));
        }

        m_currentMenu->adjustSize();

        pos = QPoint(qBound(geo.x(), pos.x(), geo.x() + geo.width() - m_currentMenu->width()),
                     qBound(geo.y(), pos.y(), geo.y() + geo.height() - m_currentMenu->height()));

        if (view() == FullView) {
            if (m_currentMenu->isVisible()) {
                m_currentMenu->move(pos);
            } else {
                m_currentMenu->installEventFilter(this);
                m_currentMenu->winId(); // create window handle
                m_currentMenu->windowHandle()->setTransientParent(ctx->window());
                m_currentMenu->popup(pos);
            }
        } else if (view() == CompactView) {
            if (m_currentMenu->isEmpty()) {
                // Do not try to pop up an empty menu in case the application gives us one.
                return;
            }
            m_currentMenu->popup(pos);
            connect(actionMenu, &QMenu::aboutToHide, this, &AppMenuApplet::onMenuAboutToHide, Qt::UniqueConnection);
        }

        setCurrentIndex(idx);
        m_menuVisible = true;
        Q_EMIT menuIsShownChanged();
    } else {
        const QVariant data = m_model->index(idx, 0).data(AppMenuModel::ActionRole);
        if (QAction *action = data.value<QAction *>()) {
            Q_ASSERT(!action->menu());
            action->trigger();
        }
    }
}

// FIXME TODO does not work on submenus
bool AppMenuApplet::eventFilter(QObject *watched, QEvent *event)
{
    auto *menu = qobject_cast<QMenu *>(watched);

    if (!menu) {
        return false;
    }

    if (event->type() == QEvent::KeyPress) {
        auto *e = static_cast<QKeyEvent *>(event);

        // TODO right to left languages
        if (e->key() == Qt::Key_Left) {
            int desiredIndex = m_currentIndex - 1;
            Q_EMIT requestActivateIndex(desiredIndex);
            return true;
        } else if (e->key() == Qt::Key_Right) {
            if (menu->activeAction() && menu->activeAction()->menu()) {
                return false;
            }

            int desiredIndex = m_currentIndex + 1;
            Q_EMIT requestActivateIndex(desiredIndex);
            return true;
        }

    } else if (event->type() == QEvent::MouseMove) {
        auto *e = static_cast<QMouseEvent *>(event);

        if (!m_buttonGrid || !m_buttonGrid->window()) {
            return false;
        }

        // Support Fitt's Law and take care of the panel margins.
        QPointF windowLocalPos = m_buttonGrid->window()->mapFromGlobal(e->globalPosition());
        QPointF buttonGridLocalPos = m_buttonGrid->mapFromScene(windowLocalPos);

        QVariant appletsVisualGeomVariant = m_buttonGrid->window()->property("_applets_layout_geometry");
        QRect windowVisualGeom = m_buttonGrid->window()->geometry();

        if (appletsVisualGeomVariant.isValid()) {
            QRect appletsVisualGeom = appletsVisualGeomVariant.toRect();
            appletsVisualGeom.moveTopLeft(windowVisualGeom.topLeft());
            windowVisualGeom = appletsVisualGeom;
        }

        if (inPanel() && windowVisualGeom.contains(e->globalPosition().toPoint()) && !m_buttonGrid->contains(buttonGridLocalPos)) {
            if (formFactor() == Plasma::Types::Horizontal) {
                buttonGridLocalPos.setY(1);
            } else {
                buttonGridLocalPos.setX(1);
            }
        }

        auto *item = m_buttonGrid->childAt(buttonGridLocalPos.x(), buttonGridLocalPos.y());

        if (!item) {
            return false;
        }

        bool ok;
        const int buttonIndex = item->property("buttonIndex").toInt(&ok);

        if (!ok) {
            return false;
        }

        Q_EMIT requestActivateIndex(buttonIndex);
    } else if (event->type() == QEvent::Leave) {
        if (!m_buttonGrid || !m_buttonGrid->window()) {
            return false;
        }

        m_buttonGrid->setProperty("currentIndex", -1);
    }

    return false;
}

K_PLUGIN_CLASS(AppMenuApplet)

#include "appmenuapplet.moc"
#include "moc_appmenuapplet.cpp"
