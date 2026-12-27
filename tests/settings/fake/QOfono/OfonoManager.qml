// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

QtObject {
    readonly property var modems: FakeOfono.modems
    readonly property string defaultModem: modems.length > 0 ? modems[0] : ""
}
