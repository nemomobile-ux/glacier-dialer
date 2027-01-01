/*
 * Copyright 2014 Aleksi Suomalainen <suomalainen.aleksi@gmail.com>
 * Copyright (C) 2023 Chupligin Sergey <neochapay@gmail.com>
 *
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
import QOfono 0.2
import Nemo.Dialogs 1.0

import "../components"

Item {
    id: dialer
    anchors.fill: parent

    property alias dialerNumber: dialedNumber.text
    // USSD codes and the IMEI come from the SIM for calls
    readonly property string modemPath: main.callModem !== "" ? main.callModem : ofonoManager.defaultModem
    // Sends USSD and MMI codes; the UI test puts a stand-in here
    property QtObject supplementaryServices: ussd

    function showMessage(heading, message) {
        ussdDialog.headingText = heading
        ussdDialog.subLabelText = message
        ussdDialog.open()
    }

    function showImei() {
        showMessage(qsTr("IMEI"), modem.serial !== "" ? modem.serial : qsTr("unknown"))
    }

    OfonoManager {
        id: ofonoManager;
    }

    OfonoModem {
        id: modem
        modemPath: dialer.modemPath
    }

    OfonoSupplementaryServices {
        id: ussd
        modemPath: dialer.modemPath

        onStateChanged: {
            console.log("supplemetary services state " + state)
        }

    }

    Connections {
        target: dialer.supplementaryServices
        function onUssdResponse(response) {
            dialer.showMessage(qsTr("Network message"), response)
        }
        function onNotificationReceived(message) {
            dialer.showMessage(qsTr("Network message"), message)
        }
        // The network waits for a reply, for example the number of a menu item
        function onRequestReceived(message) {
            ussdReplyDialog.subLabelText = message
            ussdReply.text = ""
            ussdReplyDialog.open()
            ussdReply.forceActiveFocus()
        }
    }

    // The dialogs cover the whole window with the header, as the dialogs of ApplicationWindow do
    Dialog {
        id: ussdDialog
        parent: main.pageStack.parent
        acceptText: qsTr("Ok")
        inline: false
        onAccepted: {
            close()
            dialedNumber.text = ""
        }
    }

    CustomDialog {
        id: ussdReplyDialog
        parent: main.pageStack.parent
        inline: false
        headingText: qsTr("Network message")
        cancelText: qsTr("Cancel")
        acceptText: qsTr("Send")
        acceptEnabled: ussdReply.text !== ""
        content: TextField {
            id: ussdReply
            width: parent.width
            inputMethodHints: Qt.ImhDialableCharactersOnly
        }
        onAccepted: dialer.supplementaryServices.respond(ussdReply.text)
        onCanceled: {
            dialer.supplementaryServices.cancel()
            dialedNumber.text = ""
        }
    }


    Item {
        id: numForDialing
        height: Theme.itemHeightLarge
        width: parent.width

        TextEdit {
            id: dialedNumber
            width: dialer.width-dialedNumber.height
            height: Theme.itemHeightLarge
            font.pixelSize: numForDialing.height*0.85
            color: Theme.accentColor
            horizontalAlignment: TextEdit.AlignRight
            // As on other phones, the IMEI shows at once; other codes wait for the call button
            onTextChanged: {
                if (text === "*#06#") {
                    dialer.showImei()
                }
            }
        }

        // The icon about as high as the digits; the tap area is the whole square next to the number
        NemoIcon {
            width: dialedNumber.height * 0.6
            height: width
            source: "image://theme/backspace"
            fillMode: Image.PreserveAspectFit
            color: dialedNumberBackspaceMouse.pressed ? Theme.accentColor : Theme.textColor

            anchors{
                left: dialedNumber.right
                leftMargin: dialedNumber.height * 0.2
                verticalCenter: dialedNumber.verticalCenter
            }

            MouseArea{
                id: dialedNumberBackspaceMouse
                anchors.fill: parent
                anchors.margins: -dialedNumber.height * 0.2
                onClicked: {
                    dialedNumber.text = dialedNumber.text.substring(0, dialedNumber.text.length - 1)
                }
                onPressAndHold: {
                    dialedNumber.text = "";
                }
            }
        }
    }

    // A tap on a contact calls its number, as on Android
    ContactMatches {
        id: contactMatches
        width: parent.width
        anchors {
            top: numForDialing.bottom
            bottom: dialerButtons.top
            bottomMargin: Theme.itemSpacingSmall
        }
        number: dialedNumber.text
        onNumberSelected: function(number) {
            dialedNumber.text = number
            telephone.dial(telephone.defaultProviderId, Person.normalizePhoneNumber(number))
        }
    }

    Grid {
        id: dialerButtons
        width: parent.width
        height: Theme.itemHeightExtraLarge*4 + Theme.itemSpacingLarge*3
        anchors {
            bottom: dimmer.top
            bottomMargin: Theme.itemSpacingLarge
        }
        spacing: Theme.itemSpacingLarge

        columns: 3
        rows: 4

        ListModel {
            id: buttonsModel
            ListElement { number: "1"; letters: ""; }
            ListElement { number: "2"; letters: "ABC"; }
            ListElement { number: "3"; letters: "DEF"; }
            ListElement { number: "4"; letters: "GHI"; }
            ListElement { number: "5"; letters: "JKL"; }
            ListElement { number: "6"; letters: "MNO"; }
            ListElement { number: "7"; letters: "PQRS"; }
            ListElement { number: "8"; letters: "TUV"; }
            ListElement { number: "9"; letters: "WXYZ"; }
            ListElement { number: "*"; letters: ""; }
            ListElement { number: "0"; letters: "+"; }
            ListElement { number: "#"; letters: ""; }
        }

        Repeater {
            model: buttonsModel
            delegate: DialerButton {
                width: (dialerButtons.width - Theme.itemSpacingLarge*3) /3
                height: Theme.itemHeightExtraLarge
                text: model.number
                subText: model.letters
                onPressed: {
                    telephone.startDtmfTone(model.number);
                    dialedNumber.insert(dialedNumber.text.length,model.number)
                }
                onPressAndHold: {
                    if (model.number === "0") {
                        dialedNumber.text = dialedNumber.text.replace(/0$/,"+") // replace last 0 with +
                    }
                }
                onReleased: {
                    telephone.stopDtmfTone();
                }

            }
        }
    }

    Rectangle {
        id: dimmer

        height: Theme.itemHeightLarge+Theme.itemSpacingLarge
        width: parent.width-Theme.itemSpacingLarge*2
        color: dimmerMouse.pressed ? Theme.fillDarkColor : "transparent"
        radius: Theme.itemSpacingSmall

        anchors{
            bottom: parent.bottom
            bottomMargin: Theme.itemSpacingLarge
            left: parent.left
            leftMargin: Theme.itemSpacingLarge
        }

        NemoIcon {
            id: callIconBtn
            height: Theme.itemHeightLarge
            width: height
            source: "image://theme/phone"
            anchors.centerIn: parent
            color: Theme.accentColor
        }

        MouseArea {
            id: dimmerMouse
            anchors.fill: parent
            onClicked: {
                const text = dialedNumber.text
                if (text === "*#06#") {
                    dialer.showImei()
                } else if ((text.length > 2) && text.endsWith("#")) {
                    // A USSD or MMI code such as *100#: the answer comes in onUssdResponse
                    dialer.supplementaryServices.initiate(text)
                } else {
                    const normalizedNumber = Person.normalizePhoneNumber(text)
                    telephone.dial(telephone.defaultProviderId, normalizedNumber)
                }
            }
        }

    }
}

