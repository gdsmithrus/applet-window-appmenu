/*
 * Copyright 2018  Michail Vourlakos <mvourlakos@gmail.com>
 *
 * This file is part of the libappletdecoration library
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
 *
 */

#include "schemecolors.h"

#include "commontools.h"

#include <QDebug>
#include <QDir>
#include <QFileInfo>

#include <KConfigGroup>
#include <KDirWatch>
#include <KSharedConfig>

SchemeColors::SchemeColors(QObject *parent, QString scheme, bool plasmaTheme)
    : QObject(parent)
    , m_basedOnPlasmaTheme(plasmaTheme)
{
    const QString pSchemeFile = possibleSchemeFile(scheme);

    if (QFileInfo(pSchemeFile).exists()) {
        setSchemeFile(pSchemeFile);
        m_schemeName = schemeName(pSchemeFile);

        // Track scheme file for changes.
        KDirWatch::self()->addFile(m_schemeFile);

        connect(KDirWatch::self(), &KDirWatch::dirty, this, [this](const QString &path) {
            if (path == m_schemeFile) {
                updateScheme();
            }
        });
    }

    updateScheme();
}

SchemeColors::~SchemeColors()
{
}

QColor SchemeColors::backgroundColor() const
{
    return m_activeBackgroundColor;
}

QColor SchemeColors::textColor() const
{
    return m_activeTextColor;
}

QColor SchemeColors::inactiveBackgroundColor() const
{
    return m_inactiveBackgroundColor;
}

QColor SchemeColors::inactiveTextColor() const
{
    return m_inactiveTextColor;
}

QColor SchemeColors::highlightColor() const
{
    return m_highlightColor;
}

QColor SchemeColors::highlightedTextColor() const
{
    return m_highlightedTextColor;
}

QColor SchemeColors::positiveText() const
{
    return m_positiveColor;
}

QColor SchemeColors::neutralText() const
{
    return m_neutralText;
}

QColor SchemeColors::negativeText() const
{
    return m_negativeText;
}

QColor SchemeColors::buttonTextColor() const
{
    return m_buttonTextColor;
}

QColor SchemeColors::buttonBackgroundColor() const
{
    return m_buttonBackgroundColor;
}

QColor SchemeColors::buttonHoverColor() const
{
    return m_buttonHoverColor;
}

QColor SchemeColors::buttonFocusColor() const
{
    return m_buttonFocusColor;
}

QString SchemeColors::schemeName() const
{
    return m_schemeName;
}

QString SchemeColors::schemeFile() const
{
    return m_schemeFile;
}

void SchemeColors::setSchemeFile(QString file)
{
    if (m_schemeFile == file) {
        return;
    }

    m_schemeFile = file;
    Q_EMIT schemeFileChanged();
}

QString SchemeColors::possibleSchemeFile(QString scheme)
{
    if (scheme.startsWith(QLatin1Char('/')) && scheme.endsWith(QStringLiteral("colors")) && QFileInfo(scheme).exists()) {
        return scheme;
    }

    QString tempScheme = scheme;

    if (scheme == QStringLiteral("kdeglobals")) {
        const QString settingsFile = QDir::homePath() + QStringLiteral("/.config/kdeglobals");

        if (QFileInfo(settingsFile).exists()) {
            const KSharedConfigPtr filePtr = KSharedConfig::openConfig(settingsFile);
            const KConfigGroup generalGroup(filePtr, QStringLiteral("General"));
            tempScheme = generalGroup.readEntry(QStringLiteral("ColorScheme"), QString());
        }
    }

    // Remove whitespace and dashes from the scheme name to locate its file.
    const QString schemeNameSimplified = tempScheme.simplified().remove(QLatin1Char(' ')).remove(QLatin1Char('-'));

    return AppletDecoration::standardPath(QStringLiteral("color-schemes/") + schemeNameSimplified + QStringLiteral(".colors"));
}

QString SchemeColors::schemeName(QString originalFile)
{
    if (!(originalFile.startsWith(QLatin1Char('/')) && originalFile.endsWith(QStringLiteral("colors")) && QFileInfo(originalFile).exists())) {
        return QString();
    }

    QString fileNameNoExt = originalFile;

    const int lastSlash = originalFile.lastIndexOf(QLatin1Char('/'));

    if (lastSlash >= 0) {
        fileNameNoExt.remove(0, lastSlash + 1);
    }

    if (fileNameNoExt.endsWith(QStringLiteral(".colors"))) {
        fileNameNoExt.remove(QStringLiteral(".colors"));
    }

    const KSharedConfigPtr filePtr = KSharedConfig::openConfig(originalFile);
    const KConfigGroup generalGroup(filePtr, QStringLiteral("General"));

    return generalGroup.readEntry(QStringLiteral("Name"), fileNameNoExt);
}

void SchemeColors::updateScheme()
{
    if (m_schemeFile.isEmpty() || !QFileInfo(m_schemeFile).exists()) {
        return;
    }

    const KSharedConfigPtr filePtr = KSharedConfig::openConfig(m_schemeFile);
    const KConfigGroup wmGroup(filePtr, QStringLiteral("WM"));
    const KConfigGroup selGroup(filePtr, QStringLiteral("Colors:Selection"));
    const KConfigGroup windowGroup(filePtr, QStringLiteral("Colors:Window"));
    const KConfigGroup buttonGroup(filePtr, QStringLiteral("Colors:Button"));

    m_activeBackgroundColor = windowGroup.readEntry(QStringLiteral("BackgroundNormal"), QColor());
    m_activeTextColor = windowGroup.readEntry(QStringLiteral("ForegroundNormal"), QColor());
    m_inactiveBackgroundColor = windowGroup.readEntry(QStringLiteral("BackgroundAlternate"), QColor());
    m_inactiveTextColor = windowGroup.readEntry(QStringLiteral("ForegroundInactive"), QColor());

    m_highlightColor = selGroup.readEntry(QStringLiteral("BackgroundNormal"), QColor());
    m_highlightedTextColor = selGroup.readEntry(QStringLiteral("ForegroundNormal"), QColor());

    m_positiveColor = selGroup.readEntry(QStringLiteral("ForegroundPositive"), QColor());
    m_neutralText = selGroup.readEntry(QStringLiteral("ForegroundNeutral"), QColor());
    m_negativeText = selGroup.readEntry(QStringLiteral("ForegroundNegative"), QColor());

    m_buttonTextColor = buttonGroup.readEntry(QStringLiteral("ForegroundNormal"), QColor());
    m_buttonBackgroundColor = buttonGroup.readEntry(QStringLiteral("BackgroundNormal"), QColor());
    m_buttonHoverColor = buttonGroup.readEntry(QStringLiteral("DecorationHover"), QColor());
    m_buttonFocusColor = buttonGroup.readEntry(QStringLiteral("DecorationFocus"), QColor());

    Q_EMIT colorsChanged();
}
