// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

// The people of FakePeople, in the order of the list
QtObject {
    enum RequiredPropertyType {
        NoPropertyRequired = 0,
        PhoneNumberRequired = 1
    }

    property int requiredProperty
    readonly property int count: FakePeople.people.length

    function personByRow(row) {
        return FakePeople.people[row]
    }
}
