// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

QtObject {
    property string modemPath
    readonly property string name: "Network " + modemPath
}
