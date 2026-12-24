// SPDX-License-Identifier: LGPL-2.1-or-later
#include <QDBusConnection>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QTest>

// Stands in for glacier-messages: the same method as its DBusAdaptor
class FakeMessages : public QObject {
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.nemomobile.qmlmessages")
public:
    QString remoteUid;
    bool show = false;

public slots:
    void startConversation(const QString& localUid, const QString& remoteUid, bool show)
    {
        Q_UNUSED(localUid);
        this->remoteUid = remoteUid;
        this->show = show;
    }
};

class UtMessagesInterface : public QObject {
    Q_OBJECT
private slots:
    void startConversation();
};

void UtMessagesInterface::startConversation()
{
    FakeMessages messages;
    QDBusConnection bus = QDBusConnection::connectToBus(QDBusConnection::SessionBus, "messages");
    QVERIFY(bus.registerObject("/", &messages, QDBusConnection::ExportAllSlots));
    QVERIFY(bus.registerService("org.nemomobile.qmlmessages"));

    QQmlEngine engine;
    QQmlComponent component(&engine, QUrl::fromLocalFile(QML_DIR "/components/MessagesInterface.qml"));
    QScopedPointer<QObject> messagesInterface(component.create());
    QVERIFY2(messagesInterface, qPrintable(component.errorString()));

    QMetaObject::invokeMethod(messagesInterface.get(), "startConversation",
        Q_ARG(QVariant, "/org/freedesktop/Telepathy/Account/ring/tel/account0"), Q_ARG(QVariant, "+447700900318"));

    QTRY_COMPARE(messages.remoteUid, QString("+447700900318"));
    QVERIFY(messages.show);
}

QTEST_GUILESS_MAIN(UtMessagesInterface)
#include "ut_messagesinterface.moc"
