// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest

import org.nemomobile.contacts 1.0

import "../../src/qml/components"

// The contacts under the number on the dial pad, from a fake address book (fake/org/nemomobile/contacts)
TestCase {
    id: testCase
    name: "ContactMatches"
    when: windowShown
    // For the visible property and the tap
    visible: true
    width: 360
    height: 720

    Component {
        id: matchesComponent
        ContactMatches {
            width: testCase.width
            height: testCase.height
        }
    }

    SignalSpy {
        id: selectedSpy
        signalName: "numberSelected"
    }

    function init() {
        FakePeople.people = [
            { displayLabel: "Aisha Rahman", phoneDetails: [{ number: "+2547129913596" }] },
            { displayLabel: "Helena Svensson", phoneDetails: [{ number: "+46 70 174 06 39" },
                                                              { number: "+46 8 555 012 34" }] },
            { displayLabel: "Liam Murphy", phoneDetails: [{ number: "+353 877179542" }] },
            { displayLabel: "Nora Kovač", phoneDetails: [{ number: "+385 91203849" }] }
        ]
    }

    function createMatches(number) {
        const matches = createTemporaryObject(matchesComponent, testCase, { number: number })
        verify(matches, "ContactMatches created")
        return matches
    }

    function rows(matches) {
        return matches.matches.map(function(row) { return row.person.displayLabel + " " + row.number })
    }

    function test_noNumberNoRows() {
        const matches = createMatches("")
        compare(matches.count, 0)
        verify(!matches.visible)
    }

    // Any part of a number, without the spaces of the address book
    function test_digitMatch() {
        const matches = createMatches("70174")
        compare(rows(matches), ["Helena Svensson +46 70 174 06 39"])
        verify(matches.visible)
        // No row looks chosen
        compare(matches.currentIndex, -1)
    }

    // Only the second number of a person matches
    function test_digitMatchSecondNumber() {
        compare(rows(createMatches("555012")), ["Helena Svensson +46 8 555 012 34"])
    }

    // Typing more digits narrows the list
    function test_digitMatchNarrows() {
        const matches = createMatches("12")
        compare(rows(matches), ["Aisha Rahman +2547129913596", "Helena Svensson +46 8 555 012 34",
                                "Nora Kovač +385 91203849"])
        matches.number = "120"
        compare(rows(matches), ["Nora Kovač +385 91203849"])
    }

    // The letters of the keys at the start of a word of the name; every number of the person
    function test_letterMatch() {
        compare(rows(createMatches("5426")), ["Liam Murphy +353 877179542"])
        compare(rows(createMatches("687")), ["Liam Murphy +353 877179542"])
        compare(rows(createMatches("4353")), ["Helena Svensson +46 70 174 06 39", "Helena Svensson +46 8 555 012 34"])
    }

    // Letters with accents count as the letter: Kovač is 56822
    function test_letterMatchWithAccent() {
        compare(rows(createMatches("56822")), ["Nora Kovač +385 91203849"])
    }

    // 0 and 1 have no letters; * and # are no names
    function test_noMatch() {
        compare(createMatches("000").count, 0)
        compare(createMatches("*21#").count, 0)
        const matches = createMatches("99999")
        compare(matches.count, 0)
        verify(!matches.visible)
    }

    // The address book loads after the dial pad: the rows follow
    function test_peopleLoadLater() {
        FakePeople.people = []
        const matches = createMatches("5426")
        compare(matches.count, 0)
        init()
        compare(rows(matches), ["Liam Murphy +353 877179542"])
    }

    // A tap on a row gives its number to the dialer
    function test_tap() {
        const matches = createMatches("4353")
        selectedSpy.target = matches
        selectedSpy.clear()
        waitForRendering(matches)
        tryVerify(function() { return matches.itemAtIndex(1) !== null })
        const row = matches.itemAtIndex(1)
        compare(row.label, "Helena Svensson")
        compare(row.description, "+46 8 555 012 34")
        mouseClick(row)
        compare(selectedSpy.count, 1)
        compare(selectedSpy.signalArguments[0][0], "+46 8 555 012 34")
    }
}
