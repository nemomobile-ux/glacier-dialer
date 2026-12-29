/*
  Copyright (C) 2013 Jolla Ltd.
  Contact: Thomas Perl <thomas.perl@jollamobile.com>
  Copyright (C) 2018 Chupligin Sergey <neochapay@gmail.com>
  All rights reserved.

  You may use this file under the terms of BSD license as follows:

  Redistribution and use in source and binary forms, with or without
  modification, are permitted provided that the following conditions are met:
    * Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.
    * Redistributions in binary form must reproduce the above copyright
      notice, this list of conditions and the following disclaimer in the
      documentation and/or other materials provided with the distribution.
    * Neither the name of the Jolla Ltd nor the
      names of its contributors may be used to endorse or promote products
      derived from this software without specific prior written permission.

  THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
  ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
  WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
  DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS OR CONTRIBUTORS BE LIABLE FOR
  ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
  (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
  LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
  ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
  (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
  SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*/

#ifdef QT_QML_DEBUG
#include <QtQuick>
#endif
#include <QtGui/QGuiApplication>

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QScreen>
#include <QtCore/QString>
#include <QtQml>
#include <QtQuick/QQuickView>

#include <glacierapp.h>
#include <qofono-qt6/qofonocallvolume.h>

#include "dbusadaptor.h"
#include "telurl.h"

// A tel: link puts its number on the dial pad, and the user calls with the call button. Android does the same, and
// RFC 3966 asks for a confirmation before a link calls.
static void openArguments(QQuickWindow* window, const QStringList& arguments)
{
    for (const QString& argument : arguments) {
        QString number = telUrlNumber(argument);
        if (!number.isEmpty()) {
            QMetaObject::invokeMethod(window, "showDialPad", Q_ARG(QVariant, number));
        }
    }
}

Q_DECL_EXPORT int main(int argc, char* argv[])
{
    QGuiApplication* app = GlacierApp::app(argc, argv);
    app->setOrganizationName("NemoMobile");
    // The QML plugin of QOfono has no call volume
    qmlRegisterType<QOfonoCallVolume>("org.glacier.dialer", 1, 0, "OfonoCallVolume");

    QQuickWindow* window = GlacierApp::showWindow();

    window->setTitle(QObject::tr("Dialer"));
    window->setIcon(QIcon("/usr/share/glacier-dialer/images/glacier-dialer.png"));

    if (!window) {
        qWarning("Error: Your root item has to be a Window.");
        return -1;
    }

    // Also without --prestart: the dialer stays for incoming calls, and a later --prestart exits
    app->setQuitOnLastWindowClosed(false);
    new DBusAdaptor(window);
    new CallHistoryAdaptor(window);
    new VoicecallUiAdaptor(window);

    // "gio open tel:..." starts the dialer with the link, or gives the link to the running dialer
    openArguments(window, app->arguments().mid(1));
    QObject::connect(GlacierApp::instance(), &GlacierApp::argumentsReceived, window,
        [window](const QStringList& arguments) { openArguments(window, arguments); });

    return app->exec();
}
