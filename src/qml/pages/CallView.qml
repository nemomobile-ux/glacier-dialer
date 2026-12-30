/*
 * Copyright 2014 Aleksi Suomalainen <suomalainen.aleksi@gmail.com>
 * Copyright 2018-2023 Chupligin Sergey <neochapay@gmail.com>
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
*/
import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

import org.nemomobile.contacts 1.0
import org.nemomobile.qmlcontacts 1.0
import org.nemomobile.commhistory 1.0
import QOfono 0.2
import Nemo.DBus
import org.glacier.dialer 1.0

import "../components"

Page {
    id: call
    headerTools: HeaderToolsLayout {
        id: tools
        title: call.state === "incoming" ? qsTr("Incoming call") : qsTr("Call")
    }

    state: telephone.activeVoiceCall ? telephone.activeVoiceCall.statusText : 'disconnected'
    states: [
        State {name:'active'},
        State {name:'held'},
        State {name:'dialing'},
        State {name:'alerting'},
        State {name:'incoming'},
        State {name:'waiting'},
        State {name:'disconnected'}
    ]

    property var telephone
    // The modem of the call, from voicecall's provider "ofono-/path": an incoming call can come to any SIM
    readonly property string modemPath: telephone && telephone.activeVoiceCall && telephone.activeVoiceCall.providerId
                                        ? telephone.activeVoiceCall.providerId.replace(/^ofono-/, "")
                                        : ofonoManager.defaultModem
    // The UI steps put a stand-in here
    property QtObject callVolume: OfonoCallVolume {
        modemPath: call.modemPath
    }

    // The UI steps put a stand-in here
    property QtObject voiceCallManager: OfonoVoiceCallManager {
        modemPath: call.modemPath
    }
    // oFono refuses new tones while it still sends others: keep the keys pressed meanwhile and send them after
    property string queuedTones: ""
    property bool sendingTones: false

    function sendTones(tones) {
        call.queuedTones += tones
        if (!call.sendingTones) {
            call.sendQueuedTones()
        }
    }

    function sendQueuedTones() {
        call.sendingTones = call.queuedTones !== ""
        if (call.sendingTones) {
            const tones = call.queuedTones
            call.queuedTones = ""
            call.voiceCallManager.sendTones(tones)
        }
    }

    Connections {
        target: call.voiceCallManager
        function onSendTonesComplete(status) {
            call.sendQueuedTones()
        }
    }

    OfonoManager {
        id: ofonoManager
    }
    // voicecall switches the loudspeaker through this service; without it the button stays off
    property QtObject playbackManager: DBusInterface {
        service: "org.maemo.Playback.Manager"
        path: "/org/maemo/Playback/Manager"
        iface: "org.maemo.Playback.Manager"
        watchServiceStatus: true
    }
    // The next call starts with the microphone on
    onStateChanged: {
        if (call.state === "disconnected" && call.callVolume.muted) {
            call.callVolume.muted = false
        }
        if (call.state === "disconnected") {
            call.queuedTones = ""
            call.sendingTones = false
        }
    }
    property string lineId: (telephone && telephone.activeVoiceCall) ? telephone.activeVoiceCall.lineId : ""
    onLineIdChanged: {
        main.activeVoiceCallPerson = peopleModel.personByPhoneNumber(lineId, true);
    }

    Column {
        objectName: "callInfo"
        width: parent.width
        height: parent.height - buttonRow.height

        spacing: 30

        Text {
            id:tLineId
            width: parent.width;
            height: Theme.itemHeightLarge

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter

            font.pointSize: Theme.fontSizeLarge
            color: Theme.textColor

            text: main.activeVoiceCallPerson
                  ? main.activeVoiceCallPerson.displayLabel
                  : (telephone.activeVoiceCall ? telephone.activeVoiceCall.lineId : '');
        }

        ContactAvatarImage {
            id: avatar
            objectName: "callAvatar"
            visible: !keypad.visible
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.itemWidthMedium
            height: width
            contact: main.activeVoiceCallPerson
        }


        // DTMF tones for the menus of the other side
        Grid {
            id: keypad
            objectName: "callKeypad"
            visible: keypadButton.checked && callControls.visible
            anchors.horizontalCenter: parent.horizontalCenter
            columns: 3
            spacing: Theme.itemSpacingLarge

            Repeater {
                model: ["1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"]
                delegate: DialerButton {
                    id: key
                    required property string modelData
                    width: (call.width - Theme.itemSpacingLarge * 4) / 3
                    height: Theme.itemHeightExtraLarge
                    text: key.modelData
                    onPressed: {
                        if (call.telephone.activeVoiceCall) {
                            call.sendTones(key.modelData)
                            sentTones.text += key.modelData
                        }
                    }
                }
            }
        }

        Text {
            id: sentTones
            objectName: "sentTones"
            width: parent.width
            visible: keypad.visible
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideLeft
            font.pointSize: Theme.fontSizeLarge
            color: Theme.accentColor
        }

        Text {
            id:tVoiceCallDuration
            anchors.horizontalCenter: parent.horizontalCenter
            font.pointSize: Theme.fontSizeMedium
            color: Theme.textColor
            visible: call.state == "active"
            text: telephone.activeVoiceCall ? main.secondsToTimeString(telephone.activeVoiceCall.duration/1000) : '00:00:00'
        }

        Rectangle {
            // add some space
            width: parent.width
            color: "transparent"
            height:  Theme.itemHeightLarge
        }

        // Nothing to mute while the phone rings
        Row {
            id: callControls
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Theme.itemSpacingHuge
            visible: call.state !== "incoming"

            CallToggleButton {
                id: muteButton
                objectName: "muteButton"
                iconName: "microphone-alt-slash"
                text: qsTr("Mute")
                enabled: call.callVolume.ready
                checked: call.callVolume.muted
                onClicked: call.callVolume.muted = !call.callVolume.muted
            }
            CallToggleButton {
                id: speakerButton
                objectName: "speakerButton"
                iconName: "volume-up"
                text: qsTr("Speaker")
                enabled: call.playbackManager.status === DBusInterface.Available
                checked: call.telephone.audioMode === "ihf"
                onClicked: call.telephone.audioMode = speakerButton.checked ? "earpiece" : "ihf"
            }
            CallToggleButton {
                id: keypadButton
                objectName: "keypadButton"
                iconName: "keyboard"
                text: qsTr("Keypad")
                checkable: true
            }
        }

    }


    // As tall as the buttons of a ringing alarm: easy to hit at once
    Row {
        id: buttonRow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: Theme.itemHeightLarge
        spacing: 1

        Button {
            id: answerButton
            objectName: "answerButton"
            width: (buttonRow.width - buttonRow.spacing) / 2
            height: buttonRow.height
            primary: true
            text: qsTr("Answer")
            onClicked: if (telephone.activeVoiceCall) telephone.activeVoiceCall.answer()
            visible: call.state == "incoming"
        }

        Button {
            id: hangUpButton
            objectName: "hangUpButton"
            width: answerButton.visible ? answerButton.width : buttonRow.width
            height: buttonRow.height
            destructive: true
            text: qsTr("Hang up")

            onClicked: {
                if(telephone.activeVoiceCall) {
                    telephone.activeVoiceCall.hangup();
                }
            }
        }
    }
}

