// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

// Keeps the value in memory, not in dconf
QtObject {
    property string key
    property var defaultValue
    property var value: defaultValue
}
