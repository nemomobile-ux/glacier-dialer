// SPDX-License-Identifier: LGPL-2.1-or-later
pragma Singleton
import QtQuick

// What the fake oFono knows: the modems, and whether the network refuses changes
QtObject {
    property var modems: ["/phonesim"]
    property bool refuse: false
}
