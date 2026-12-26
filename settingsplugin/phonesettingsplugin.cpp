// SPDX-License-Identifier: LGPL-2.1-or-later
#include "phonesettingsplugin.h"

PhoneSettingsPlugin::PhoneSettingsPlugin(QObject* parent)
    : GlacierSettingsPlugin(parent)
    , m_ofonoManager(new QOfonoManager(this))
{
    // Without a modem the page has nothing to show: glacier-settings lists it as disabled
    connect(m_ofonoManager, &QOfonoManager::modemsChanged, this, [this]() { emit pluginChanged(id()); });
}
