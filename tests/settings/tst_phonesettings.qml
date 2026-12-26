// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtTest

import Nemo.Controls
import QOfono 0.2

// The "Phone" page of glacier-settings with a fake oFono (fake/QOfono): no modem, no network
TestCase {
    id: testCase
    name: "PhoneSettings"
    when: windowShown
    width: 360
    height: 720

    Component {
        id: windowComponent
        ApplicationWindow {}
    }

    function init() {
        FakeOfono.modems = ["/phonesim"]
        FakeOfono.refuse = false
    }

    function find(item, accept) {
        if (accept(item)) {
            return item
        }
        for (const list of [item.children, item.resources]) {
            for (let i = 0; list && i < list.length; ++i) {
                const found = find(list[i], accept)
                if (found) {
                    return found
                }
            }
        }
        return null
    }

    function findAll(item, accept, found) {
        if (accept(item)) {
            found.push(item)
        }
        for (const list of [item.children, item.resources]) {
            for (let i = 0; list && i < list.length; ++i) {
                findAll(list[i], accept, found)
            }
        }
        return found
    }

    function openPage() {
        const window = createTemporaryObject(windowComponent, testCase, {width: testCase.width, height: testCase.height})
        window.visible = true
        const page = window.pageStack.push(Qt.resolvedUrl("../../settingsplugin/phone.qml"))
        verify(page, "phone.qml loaded")
        tryVerify(function() { return !window.pageStack.busy }, 5000)
        waitForRendering(page)
        return page
    }

    function forwardingOf(page) {
        return find(page, function(item) { return item.voiceBusy !== undefined })
    }

    function callSettingsOf(page) {
        return find(page, function(item) { return item.hideCallerId !== undefined })
    }

    function row(page, label) {
        const found = find(page, function(item) { return item.label === label && item.description !== undefined })
        verify(found, "row " + label)
        return found
    }

    function visibleText(page, text) {
        return find(page, function(item) { return item.text === text && item.visible && item.width > 0 })
    }

    function test_forwardingRows() {
        const page = openPage()
        const forwarding = forwardingOf(page)
        compare(forwarding.modemPath, "/phonesim")
        compare(row(page, "Always").description, "Off")
        compare(row(page, "When busy").description, "Off")
        compare(row(page, "When not answered").description, "Off")
        compare(row(page, "When unreachable").description, "Off")
        forwarding.voiceNotReachable = "+420111222333"
        compare(row(page, "When unreachable").description, "+420111222333")
        verify(!visibleText(page, "SIM 1"), "no SIM title with one modem")
        verify(!visibleText(page, "Preferred SIM for calls"), "no SIM choice with one modem")
    }

    function test_setAndClearForwarding() {
        const page = openPage()
        const forwarding = forwardingOf(page)
        const busy = row(page, "When busy")
        mouseClick(busy)
        const dialog = find(page, function(item) { return item.kind !== undefined })
        verify(dialog, "forwarding dialog")
        tryVerify(function() { return dialog.visible && dialog.y === 0 }, 2000, "dialog open")
        const number = find(page, function(item) { return item.placeholderText === "Phone number" })
        verify(number, "number field")
        compare(number.text, "")
        number.text = " +420777123456 "
        const save = visibleText(page, "Save")
        verify(save, "Save button")
        mouseClick(save)
        compare(forwarding.voiceBusy, "+420777123456")
        compare(busy.description, "+420777123456")
        tryVerify(function() { return !dialog.visible }, 2000, "dialog closed")

        mouseClick(busy)
        tryVerify(function() { return dialog.visible && dialog.y === 0 }, 2000, "dialog open again")
        compare(number.text, "+420777123456")
        number.text = ""
        mouseClick(save)
        compare(forwarding.voiceBusy, "")
        compare(busy.description, "Off")
    }

    function test_noReplyDelay() {
        const page = openPage()
        const forwarding = forwardingOf(page)
        const delay = find(page, function(item) { return item.fixedWidth !== undefined && item.model.count === 6 })
        verify(delay, "delay buttons")
        verify(!delay.visible, "no delay without forwarding")
        forwarding.voiceNoReply = "+420777123456"
        verify(delay.visible)
        compare(delay.currentIndex, 3)
        waitForRendering(page)
        const last = find(delay, function(item) { return item.objectName === "button5" })
        mouseClick(last)
        compare(forwarding.voiceNoReplyTimeout, 30)
        compare(delay.currentIndex, 5)
    }

    function test_callWaitingAndCallerId() {
        const page = openPage()
        const callSettings = callSettingsOf(page)
        const waiting = find(page, function(item) { return item.text === "Call waiting" && item.checked !== undefined })
        verify(waiting, "call waiting switch")
        verify(!waiting.checked)
        mouseClick(waiting)
        compare(callSettings.voiceCallWaiting, "enabled")
        verify(waiting.checked)

        const callerId = find(page, function(item) { return item.fixedWidth !== undefined && item.model.count === 3 })
        verify(callerId, "caller ID buttons")
        compare(callerId.currentIndex, 0)
        mouseClick(find(callerId, function(item) { return item.objectName === "button2" }))
        compare(callSettings.hideCallerId, "enabled")
        mouseClick(find(callerId, function(item) { return item.objectName === "button1" }))
        compare(callSettings.hideCallerId, "disabled")
    }

    // A refused change shows an error and puts the controls back to the value of the network
    function test_refusedChange() {
        const page = openPage()
        const callSettings = callSettingsOf(page)
        FakeOfono.refuse = true
        const waiting = find(page, function(item) { return item.text === "Call waiting" && item.checked !== undefined })
        mouseClick(waiting)
        compare(callSettings.voiceCallWaiting, "disabled")
        verify(!waiting.checked)
        verify(visibleText(page, "The network did not accept the change."), "error shown")

        const callerId = find(page, function(item) { return item.fixedWidth !== undefined && item.model.count === 3 })
        mouseClick(find(callerId, function(item) { return item.objectName === "button2" }))
        compare(callSettings.hideCallerId, "default")
        compare(callerId.currentIndex, 0)

        FakeOfono.refuse = false
        mouseClick(waiting)
        compare(callSettings.voiceCallWaiting, "enabled")
        verify(!visibleText(page, "The network did not accept the change."), "error gone")
    }

    function test_twoModems() {
        FakeOfono.modems = ["/phonesim", "/phonesim2"]
        const page = openPage()
        verify(visibleText(page, "SIM 1"))
        verify(visibleText(page, "SIM 2"))
        const forwardings = findAll(page, function(item) { return item.voiceBusy !== undefined }, [])
        compare(forwardings.length, 2)
        compare(forwardings.map(function(f) { return f.modemPath }).sort(), ["/phonesim", "/phonesim2"])
    }

    function test_preferredSim() {
        FakeOfono.modems = ["/phonesim", "/phonesim2"]
        const page = openPage()
        const preferred = find(page, function(item) { return item.key === "/home/glacier/dialer/preferredModem" })
        verify(preferred, "preferred modem setting")
        compare(preferred.value, "")
        verify(visibleText(page, "Preferred SIM for calls"))
        const rows = findAll(page, function(item) { return item.selected !== undefined && String(item.label).startsWith("SIM ") }, [])
        compare(rows.length, 2)
        compare(rows[1].description, "Network /phonesim2")
        verify(rows[0].selected && !rows[1].selected, "the first SIM without a choice")

        mouseClick(rows[1])
        compare(preferred.value, "/phonesim2")
        verify(!rows[0].selected && rows[1].selected)

        // A SIM that is gone: the dialer uses the first one again
        FakeOfono.modems = ["/phonesim", "/phonesim3"]
        tryVerify(function() {
            const now = findAll(page, function(item) { return item.selected !== undefined && String(item.label).startsWith("SIM ") }, [])
            return now.length === 2 && now[0].selected && !now[1].selected
        })
    }

    function test_noModem() {
        FakeOfono.modems = []
        const page = openPage()
        verify(visibleText(page, "SIM cards unavailable"))
        compare(findAll(page, function(item) { return item.voiceBusy !== undefined }, []).length, 0)
    }
}
