// SPDX-License-Identifier: LGPL-2.1-or-later
pragma ComponentBehavior: Bound

import QtQuick

import Nemo
import Nemo.Controls

import org.nemomobile.contacts 1.0
import org.nemomobile.qmlcontacts 1.0

// The contacts that match the number on the dial pad, as on Android: by the digits of a phone number, or by the
// letters of the keys in a word of the name (2 = ABC, 3 = DEF, ...). One row for each number; a tap calls it.
ListView {
    id: matchList

    // The keys typed on the dial pad
    property string number

    signal numberSelected(string number)

    // The rows: {person, number}
    property var matches: []

    model: matches
    clip: true
    visible: matches.length > 0

    // The digits of the keys for a word: "Kovač" is 56822
    function keypadDigits(word) {
        const keys = ["ABC", "DEF", "GHI", "JKL", "MNO", "PQRS", "TUV", "WXYZ"]
        // Letters without their accents: Č is C
        const letters = word.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toUpperCase()
        let digits = ""
        for (const letter of letters) {
            const key = keys.findIndex(function(keyLetters) { return keyLetters.indexOf(letter) >= 0 })
            digits += key >= 0 ? String(key + 2) : letter
        }
        return digits
    }

    function updateMatches() {
        const found = []
        // Only the keys 2-9 have letters
        const byLetters = /^[2-9]+$/.test(number)
        for (let row = 0; number !== "" && row < people.count; ++row) {
            const person = people.personByRow(row)
            const words = person.displayLabel.split(/[\s-]+/)
            const nameMatches = byLetters && words.some(function(word) {
                return keypadDigits(word).startsWith(number)
            })
            for (const phone of person.phoneDetails) {
                // The number as it is dialed: without spaces, dashes and brackets
                const dialed = phone.number.replace(/[^0-9+*#]/g, "")
                if (nameMatches || dialed.indexOf(number) >= 0) {
                    found.push({ person: person, number: phone.number })
                }
            }
        }
        matches = found
        // A new model selects the first row: the highlight is only for the arrow keys
        currentIndex = -1
    }

    onNumberChanged: updateMatches()

    // Only contacts with a number. No filterType: setting it can drop the required property in the plugin.
    PeopleModel {
        id: people
        requiredProperty: PeopleModel.PhoneNumberRequired
        onCountChanged: matchList.updateMatches()
    }

    delegate: ListViewItemWithActions {
        id: matchItem
        required property var modelData
        width: matchList.width
        label: modelData.person.displayLabel
        description: modelData.number
        showNext: false
        iconDelegate: Component {
            ContactAvatarImage {
                width: parent.width
                height: parent.height
                contact: matchItem.modelData.person
            }
        }
        onClicked: matchList.numberSelected(modelData.number)
    }
}
