/*
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

#include "telurl.h"

#include <QRegularExpression>
#include <QUrl>

// The phone number of a tel: link (RFC 3966): "tel:+1-201-555-0123;ext=1" gives "+12015550123". Parameters like
// ";ext=" are left out. Other links, and numbers with other characters than digits, "*" and "#" after an optional
// "+", give an empty string.
QString telUrlNumber(const QString& url)
{
    if (!url.startsWith(QLatin1String("tel:"), Qt::CaseInsensitive)) {
        return QString();
    }
    QString number = url.mid(4).section(QLatin1Char(';'), 0, 0);
    number = QUrl::fromPercentEncoding(number.toUtf8());
    // The visual separators of RFC 3966, and spaces
    number.remove(QRegularExpression(QStringLiteral("[\\s().-]")));
    if (!QRegularExpression(QStringLiteral("^\\+?[0-9*#]+$")).match(number).hasMatch()) {
        return QString();
    }
    return number;
}
