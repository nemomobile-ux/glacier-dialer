// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest

import "../../src/qml/components"

// The dial pad with a fake oFono (fake/QOfono) and a fake address book (../contactmatches/fake)
TestCase {
    id: testCase
    name: "Dialer"
    when: windowShown
    // For the tap
    visible: true
    width: 360
    height: 720

    // Dialer.qml warns that main (the app window) is missing; the test does not open its dialogs
    Component {
        id: dialerComponent
        Dialer {}
    }

    // The delete key: the icon next to the field with the number
    function deleteKey(item) {
        const children = Array.from(item.children)
        if (children.some(child => child instanceof TextEdit)) {
            return children.find(child => child instanceof Image) || null
        }
        for (const child of children) {
            const found = deleteKey(child)
            if (found) {
                return found
            }
        }
        return null
    }

    function test_deleteKeyIcon() {
        const dialer = createTemporaryObject(dialerComponent, testCase)
        verify(dialer, "Dialer created")
        dialer.dialerNumber = "123"
        const key = deleteKey(dialer)
        verify(key, "delete key found")
        compare(key.source.toString(), "image://theme/backspace")
        // The theme has the icon, and it is not squeezed into the square
        tryCompare(key, "status", Image.Ready)
        verify(key.paintedWidth > key.paintedHeight, "backspace icon keeps its proportions")
        mouseClick(key)
        compare(dialer.dialerNumber, "12")
        // The tap area is larger than the icon: a tap in its corner deletes too
        const area = key.children[0]
        verify(area.width > key.width, "tap area larger than the icon")
        mouseClick(area, 2, 2)
        compare(dialer.dialerNumber, "1")
    }
}
