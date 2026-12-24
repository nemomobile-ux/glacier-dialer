// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import Nemo.DBus

// The D-Bus service of glacier-contacts; a call starts the app when it is not running
DBusInterface {
    id: contactsInterface
    service: "org.nemomobile.qmlcontacts"
    path: "/"
    iface: "org.nemomobile.qmlcontacts"

    function showContact(contactId) {
        contactsInterface.typedCall("showContact", [{ type: "i", value: contactId }])
    }

    function createContact(phoneNumber) {
        contactsInterface.typedCall("createContact", [{ type: "s", value: phoneNumber }])
    }
}
