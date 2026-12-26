// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

import Nemo
import Nemo.Controls
import QOfono 0.2

// Call forwarding, call waiting and caller ID of one SIM. oFono asks the network for each value, which takes seconds.
Column {
    id: simSettings

    property string modemPath
    property string title
    // The text of the last change that failed
    property string error: ""
    readonly property var noReplyDelays: [5, 10, 15, 20, 25, 30]
    readonly property var callerIdValues: ["default", "disabled", "enabled"]

    signal editForwarding(QtObject forwarding, string kind, string title)

    // A failed change leaves the control as the user set it: show the value of the network again
    function report(success) {
        error = success ? "" : qsTr("The network did not accept the change.")
        if (!success) {
            callWaiting.checked = Qt.binding(() => callSettings.voiceCallWaiting === "enabled")
            callerId.currentIndex = Qt.binding(() => callerIdValues.indexOf(callSettings.hideCallerId))
            noReplyDelay.currentIndex = Qt.binding(() => noReplyDelays.indexOf(forwarding.voiceNoReplyTimeout))
        }
    }

    spacing: Theme.itemSpacingSmall

    OfonoCallForwarding {
        id: forwarding
        modemPath: simSettings.modemPath
        onVoiceUnconditionalComplete: (success) => simSettings.report(success)
        onVoiceBusyComplete: (success) => simSettings.report(success)
        onVoiceNoReplyComplete: (success) => simSettings.report(success)
        onVoiceNoReplyTimeoutComplete: (success) => simSettings.report(success)
        onVoiceNotReachableComplete: (success) => simSettings.report(success)
        onGetPropertiesFailed: simSettings.error = qsTr("The network did not answer.")
    }

    OfonoCallSettings {
        id: callSettings
        modemPath: simSettings.modemPath
        onVoiceCallWaitingComplete: (success) => simSettings.report(success)
        onHideCallerIdComplete: (success) => simSettings.report(success)
        onGetPropertiesFailed: simSettings.error = qsTr("The network did not answer.")
    }

    Label {
        visible: simSettings.title !== ""
        width: parent.width
        text: simSettings.title
        font.bold: true
    }

    Label {
        visible: !forwarding.ready || !callSettings.ready
        width: parent.width
        wrapMode: Text.Wrap
        text: forwarding.valid ? qsTr("Reading the settings from the network...")
                               : qsTr("Not available while the modem is offline")
    }

    Label {
        visible: simSettings.error !== ""
        width: parent.width
        wrapMode: Text.Wrap
        color: Theme.destructiveColor
        text: simSettings.error
    }

    Label {
        width: parent.width
        text: qsTr("Call forwarding")
        font.capitalization: Font.AllUppercase
        font.pixelSize: Theme.fontSizeSmall
    }

    Repeater {
        model: [
            { kind: "voiceUnconditional", label: qsTr("Always") },
            { kind: "voiceBusy", label: qsTr("When busy") },
            { kind: "voiceNoReply", label: qsTr("When not answered") },
            { kind: "voiceNotReachable", label: qsTr("When unreachable") }
        ]
        delegate: ListViewItemWithActions {
            width: simSettings.width
            label: modelData.label
            description: forwarding[modelData.kind] !== "" ? forwarding[modelData.kind] : qsTr("Off")
            iconVisible: false
            showNext: false
            enabled: forwarding.ready
            onClicked: simSettings.editForwarding(forwarding, modelData.kind, modelData.label)
        }
    }

    Label {
        visible: noReplyDelay.visible
        width: parent.width
        wrapMode: Text.Wrap
        text: qsTr("Ring before forwarding (seconds)")
    }

    ButtonRow {
        id: noReplyDelay
        visible: forwarding.voiceNoReply !== ""
        fixedWidth: parent.width
        enabled: forwarding.ready
        model: ListModel {
            ListElement { name: "5" }
            ListElement { name: "10" }
            ListElement { name: "15" }
            ListElement { name: "20" }
            ListElement { name: "25" }
            ListElement { name: "30" }
        }
        currentIndex: simSettings.noReplyDelays.indexOf(forwarding.voiceNoReplyTimeout)
        onCurrentIndexChanged: {
            const delay = simSettings.noReplyDelays[currentIndex]
            if (currentIndex >= 0 && delay !== forwarding.voiceNoReplyTimeout) {
                forwarding.voiceNoReplyTimeout = delay
            }
        }
    }

    Label {
        width: parent.width
        text: qsTr("Calls")
        font.capitalization: Font.AllUppercase
        font.pixelSize: Theme.fontSizeSmall
    }

    CheckDelegate {
        id: callWaiting
        width: parent.width
        text: qsTr("Call waiting")
        enabled: callSettings.ready
        checked: callSettings.voiceCallWaiting === "enabled"
        onClicked: callSettings.voiceCallWaiting = checked ? "enabled" : "disabled"
    }

    Label {
        width: parent.width
        wrapMode: Text.Wrap
        text: qsTr("Show my number when I call")
    }

    ButtonRow {
        id: callerId
        fixedWidth: parent.width
        enabled: callSettings.ready
        model: ListModel {
            ListElement { name: qsTr("Default") }
            ListElement { name: qsTr("Show") }
            ListElement { name: qsTr("Hide") }
        }
        currentIndex: simSettings.callerIdValues.indexOf(callSettings.hideCallerId)
        onCurrentIndexChanged: {
            const value = simSettings.callerIdValues[currentIndex]
            if (currentIndex >= 0 && value !== callSettings.hideCallerId) {
                callSettings.hideCallerId = value
            }
        }
    }
}
