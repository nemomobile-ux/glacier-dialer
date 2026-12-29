// SPDX-License-Identifier: LGPL-2.1-or-later
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QTest>

#include "dbusadaptor.h"

class UtDBusAdaptor : public QObject {
    Q_OBJECT
private slots:
    void init();
    void cleanup();
    void show();
    void showDialPad();
    void callHistory();
    void callBack();

private:
    QDBusPendingCall call(const QString& method, const QVariantList& arguments);

    QQmlEngine* m_engine = nullptr;
    QQuickWindow* m_window = nullptr;
};

// Stands in for glacier-dialer.qml: a window with its showDialPad function
void UtDBusAdaptor::init()
{
    m_engine = new QQmlEngine;
    QQmlComponent component(m_engine);
    component.setData("import QtQuick\n"
                      "Window {\n"
                      "    property string dialed\n"
                      "    function showDialPad(number) { dialed = number }\n"
                      "    property int callHistoryOpened\n"
                      "    function openCallHistory() { callHistoryOpened++ }\n"
                      "    property string called\n"
                      "    function callNumber(number) { called = number }\n"
                      "}\n",
        QUrl());
    m_window = qobject_cast<QQuickWindow*>(component.create());
    QVERIFY2(m_window, qPrintable(component.errorString()));
    new DBusAdaptor(m_window);
    new CallHistoryAdaptor(m_window);
    new VoicecallUiAdaptor(m_window);
}

void UtDBusAdaptor::cleanup()
{
    QDBusConnection::sessionBus().unregisterObject("/");
    QDBusConnection::sessionBus().unregisterService("org.glacier.voicecall.ui");
    QDBusConnection::sessionBus().unregisterObject("/org/maemo/m");
    QDBusConnection::sessionBus().unregisterService("com.nokia.telephony.callhistory");
    QDBusConnection::sessionBus().unregisterService("com.jolla.voicecall.ui");
    delete m_window;
    delete m_engine;
}

// A call from another connection, as the launcher or glacier-contacts make it
QDBusPendingCall UtDBusAdaptor::call(const QString& method, const QVariantList& arguments)
{
    QDBusConnection caller = QDBusConnection::connectToBus(QDBusConnection::SessionBus, "caller");
    QDBusMessage message
        = QDBusMessage::createMethodCall("org.glacier.voicecall.ui", "/", "org.glacier.voicecall.ui", method);
    message.setArguments(arguments);
    return caller.asyncCall(message);
}

void UtDBusAdaptor::show()
{
    QVERIFY(!m_window->isVisible());
    QDBusPendingCall pending = call("show", { QStringList() });
    QTRY_VERIFY(pending.isFinished());
    QCOMPARE(pending.reply().type(), QDBusMessage::ReplyMessage);
    QVERIFY(m_window->isVisible());
}

void UtDBusAdaptor::showDialPad()
{
    QDBusPendingCall pending = call("showDialPad", { QString("+420777123456") });
    QTRY_VERIFY(pending.isFinished());
    QCOMPARE(pending.reply().type(), QDBusMessage::ReplyMessage);
    QCOMPARE(m_window->property("dialed").toString(), QString("+420777123456"));
    QVERIFY(m_window->isVisible());
}

// The default action of commhistoryd's missed call notification, with its arguments
void UtDBusAdaptor::callHistory()
{
    QVERIFY(!m_window->isVisible());
    QDBusConnection caller = QDBusConnection::connectToBus(QDBusConnection::SessionBus, "caller");
    QDBusMessage message = QDBusMessage::createMethodCall("com.nokia.telephony.callhistory", "/org/maemo/m",
        "com.nokia.MApplicationIf", "launch");
    message << QString("callHistory");
    QDBusPendingCall pending = caller.asyncCall(message);
    QTRY_VERIFY(pending.isFinished());
    QCOMPARE(pending.reply().type(), QDBusMessage::ReplyMessage);
    QCOMPARE(m_window->property("callHistoryOpened").toInt(), 1);
    QVERIFY(m_window->isVisible());
}

// "Call back" of commhistoryd's missed call notification, with its arguments
void UtDBusAdaptor::callBack()
{
    QVERIFY(!m_window->isVisible());
    QDBusConnection caller = QDBusConnection::connectToBus(QDBusConnection::SessionBus, "caller");
    QDBusMessage message
        = QDBusMessage::createMethodCall("com.jolla.voicecall.ui", "/", "com.jolla.voicecall.ui", "dial");
    message << QString("+420777123456");
    QDBusPendingCall pending = caller.asyncCall(message);
    QTRY_VERIFY(pending.isFinished());
    QCOMPARE(pending.reply().type(), QDBusMessage::ReplyMessage);
    QCOMPARE(m_window->property("called").toString(), QString("+420777123456"));
    QVERIFY(m_window->isVisible());
}

QTEST_MAIN(UtDBusAdaptor)
#include "ut_dbusadaptor.moc"
