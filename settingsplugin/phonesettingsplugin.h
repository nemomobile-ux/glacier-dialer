// SPDX-License-Identifier: LGPL-2.1-or-later
#ifndef PHONESETTINGSPLUGIN_H
#define PHONESETTINGSPLUGIN_H

#include <glaciersettingsplugin.h>
#include <qofono-qt6/qofonomanager.h>

// The "Phone" page of glacier-settings: call forwarding and the call settings of the network
class PhoneSettingsPlugin : public GlacierSettingsPlugin {
    Q_OBJECT
    Q_INTERFACES(GlacierSettingsPlugin)
    Q_PLUGIN_METADATA(IID "Glacier.SettingsPlugin")
public:
    explicit PhoneSettingsPlugin(QObject* parent = nullptr);
    PluginCategory category() const { return PluginCategory::Network; }
    QString id() const { return "phone"; }
    QString title() const { return tr("Phone"); }
    QString description() const { return tr("Call forwarding and call waiting"); }
    QString qmlPath() const { return "/usr/share/glacier-settings/plugins/phone/phone.qml"; }
    QString icon() const { return "image://theme/phone"; }
    bool enabled() { return !m_ofonoManager->modems().isEmpty(); }

private:
    QOfonoManager* m_ofonoManager;
};

#endif // PHONESETTINGSPLUGIN_H
