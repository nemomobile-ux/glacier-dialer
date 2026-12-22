#include <QTest>

#include "telurl.h"

class UtTelUrl : public QObject {
    Q_OBJECT
private slots:
    void number_data();
    void number();
};

void UtTelUrl::number_data()
{
    QTest::addColumn<QString>("url");
    QTest::addColumn<QString>("number");

    QTest::newRow("international") << "tel:+12345" << "+12345";
    QTest::newRow("visual separators") << "tel:+1-201-555.0123" << "+12015550123";
    QTest::newRow("brackets") << "tel:+1(201)5550123" << "+12015550123";
    QTest::newRow("spaces, percent-encoded") << "tel:+420%20777%20123%20456" << "+420777123456";
    QTest::newRow("parameters") << "tel:7042;phone-context=example.com" << "7042";
    QTest::newRow("extension") << "tel:+1-201-555-0123;ext=1234" << "+12015550123";
    QTest::newRow("service code") << "tel:*%2306%23" << "*#06#";
    QTest::newRow("upper case scheme") << "TEL:112" << "112";
    QTest::newRow("other scheme") << "sms:+12345" << "";
    QTest::newRow("no scheme") << "+12345" << "";
    QTest::newRow("option") << "--prestart" << "";
    QTest::newRow("empty") << "tel:" << "";
    QTest::newRow("letters") << "tel:1-800-FLOWERS" << "";
    QTest::newRow("plus inside") << "tel:12+34" << "";
}

void UtTelUrl::number()
{
    QFETCH(QString, url);
    QFETCH(QString, number);
    QCOMPARE(telUrlNumber(url), number);
}

QTEST_APPLESS_MAIN(UtTelUrl)

#include "ut_telurl.moc"
