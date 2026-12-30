// SPDX-License-Identifier: LGPL-2.1-or-later
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QFile>
#include <QProcess>
#include <QTemporaryDir>
#include <QTest>

static const QString voicecallUi = QStringLiteral("org.glacier.voicecall.ui");

// The dialer started without --prestart (a tel: link, a terminal), then the prestart unit
class PrestartTest : public QObject {
    Q_OBJECT
private slots:
    void initTestCase();
    void cleanupTestCase();
    void startedWithoutPrestart();
    void stillRunsAfterClose();
    void secondPrestartExits();
    void callHistoryOverDBus();
    void showOverDBus();
    void callBackOverDBus();

private:
    QTemporaryDir m_home;
    QProcess m_dialer;
};

void PrestartTest::initTestCase()
{
    QVERIFY(QDBusConnection::sessionBus().isConnected());
    QProcessEnvironment environment = QProcessEnvironment::systemEnvironment();
    environment.insert("HOME", m_home.path());
    environment.insert("XDG_DATA_HOME", m_home.path() + "/.local/share");
    environment.insert("XDG_CONFIG_HOME", m_home.path() + "/.config");
    environment.insert("XDG_CACHE_HOME", m_home.path() + "/.cache");
    environment.insert("GLACIER_TEST_STEPS", STEPS);
    environment.insert("GLACIER_TEST_DIR", m_home.path());
    m_dialer.setProcessEnvironment(environment);
    m_dialer.setProcessChannelMode(QProcess::ForwardedChannels);
    m_dialer.start(DIALER, QStringList());
    QVERIFY(m_dialer.waitForStarted());
}

void PrestartTest::cleanupTestCase()
{
    m_dialer.kill();
    m_dialer.waitForFinished();
}

void PrestartTest::startedWithoutPrestart()
{
    QDBusConnectionInterface* bus = QDBusConnection::sessionBus().interface();
    QTRY_VERIFY_WITH_TIMEOUT(bus->isServiceRegistered(voicecallUi), 120000);
    QCOMPARE(bus->servicePid(voicecallUi).value(), uint(m_dialer.processId()));
}

void PrestartTest::stillRunsAfterClose()
{
    // close-window.steps closes the window after a second
    QTest::qWait(5000);
    QCOMPARE(m_dialer.state(), QProcess::Running);
}

// Restart=on-failure of voicecall-ui-prestart.service relies on the exit code 0
void PrestartTest::secondPrestartExits()
{
    QProcess prestart;
    prestart.setProcessChannelMode(QProcess::ForwardedChannels);
    prestart.start(DIALER, { "--prestart" });
    QVERIFY(prestart.waitForFinished(120000));
    QCOMPARE(prestart.exitStatus(), QProcess::NormalExit);
    QCOMPARE(prestart.exitCode(), 0);
    QCOMPARE(QDBusConnection::sessionBus().interface()->servicePid(voicecallUi).value(), uint(m_dialer.processId()));
}

// The action of commhistoryd's missed call notification, with its signature
void PrestartTest::callHistoryOverDBus()
{
    QDBusMessage message = QDBusMessage::createMethodCall("com.nokia.telephony.callhistory", "/org/maemo/m",
        "com.nokia.MApplicationIf", "launch");
    message << QStringLiteral("callHistory");
    QDBusMessage reply = QDBusConnection::sessionBus().call(message, QDBus::Block, 120000);
    QCOMPARE(reply.type(), QDBusMessage::ReplyMessage);
    // close-window.steps takes it when the window shows the call log
    QTRY_VERIFY_WITH_TIMEOUT(QFile::exists(m_home.filePath("call-history.png")), 60000);
}

// What the launcher calls (X-Maemo-Service of the desktop file)
void PrestartTest::showOverDBus()
{
    QDBusMessage message = QDBusMessage::createMethodCall(voicecallUi, "/", voicecallUi, "show");
    message << QStringList();
    QDBusMessage reply = QDBusConnection::sessionBus().call(message, QDBus::Block, 120000);
    QCOMPARE(reply.type(), QDBusMessage::ReplyMessage);
}

// "Call back" of commhistoryd's missed call notification; without a modem the number goes to the dial pad
void PrestartTest::callBackOverDBus()
{
    QDBusMessage message
        = QDBusMessage::createMethodCall("com.jolla.voicecall.ui", "/", "com.jolla.voicecall.ui", "dial");
    message << QStringLiteral("+420777123456");
    QDBusMessage reply = QDBusConnection::sessionBus().call(message, QDBus::Block, 120000);
    QCOMPARE(reply.type(), QDBusMessage::ReplyMessage);
    // close-window.steps takes it when the dial pad shows the number
    QTRY_VERIFY_WITH_TIMEOUT(QFile::exists(m_home.filePath("call-back.png")), 60000);
}

QTEST_GUILESS_MAIN(PrestartTest)
#include "prestart_test.moc"
