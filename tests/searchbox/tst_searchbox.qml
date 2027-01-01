// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest

import Nemo

import "../../src/qml/components"

// Theme icons are white files: the search box asks for them in the text color, so they show in a light theme too
TestCase {
    id: testCase
    name: "SearchBox"
    when: windowShown
    visible: true
    width: 360
    height: 100

    Component {
        id: boxComponent
        SearchBox {}
    }

    // The Image child that shows the theme icon of the given name, with or without a color after "?"
    function themeImage(item, name) {
        for (const child of item.children) {
            if (child.source !== undefined && child.source.toString().startsWith("image://theme/" + name)) {
                return child
            }
            const image = themeImage(child, name)
            if (image) {
                return image
            }
        }
        return null
    }

    function test_iconsInTextColor_data() {
        return [
            {tag: "search", name: "search"},
            {tag: "clear", name: "chevron-left"}
        ]
    }

    function test_iconsInTextColor(data) {
        const box = createTemporaryObject(boxComponent, testCase, {searchText: "1"})
        compare(themeImage(box, data.name).source.toString(), "image://theme/" + data.name + "?" + Theme.textColor)
    }
}
