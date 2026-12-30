// SPDX-License-Identifier: LGPL-2.1-or-later
pragma Singleton
import QtQuick

// The address book of the test: {displayLabel, phoneDetails: [{number}]}
QtObject {
    property var people: []
}
