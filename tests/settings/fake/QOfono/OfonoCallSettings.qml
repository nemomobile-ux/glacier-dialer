// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

// With FakeOfono.refuse the network keeps its value and reports a failure
QtObject {
    id: callSettings
    property string modemPath
    property bool valid: true
    property bool ready: true
    property string voiceCallWaiting: "disabled"
    property string hideCallerId: "default"
    property string networkCallWaiting: "disabled"
    property string networkHideCallerId: "default"

    signal voiceCallWaitingComplete(bool success)
    signal hideCallerIdComplete(bool success)
    signal getPropertiesFailed()

    onVoiceCallWaitingChanged: {
        if (FakeOfono.refuse) {
            voiceCallWaiting = networkCallWaiting
        } else {
            networkCallWaiting = voiceCallWaiting
        }
        voiceCallWaitingComplete(!FakeOfono.refuse)
    }
    onHideCallerIdChanged: {
        if (FakeOfono.refuse) {
            hideCallerId = networkHideCallerId
        } else {
            networkHideCallerId = hideCallerId
        }
        hideCallerIdComplete(!FakeOfono.refuse)
    }
}
