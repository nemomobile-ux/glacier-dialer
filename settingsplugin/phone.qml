// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

import Nemo
import Nemo.Controls
import Nemo.Dialogs
import Nemo.Configuration
import QOfono 0.2

// The "Phone" page of glacier-settings: the SIM for calls, and the call settings of the network for each SIM, instead
// of MMI codes
Page {
    id: phonePage

    headerTools: HeaderToolsLayout {
        showBackButton: true
        title: qsTr("Phone")
    }

    OfonoManager {
        id: ofonoManager
    }

    // glacier-dialer calls with this modem
    ConfigurationValue {
        id: preferredModem
        key: "/home/glacier/dialer/preferredModem"
        defaultValue: ""
    }

    Label {
        visible: ofonoManager.modems.length === 0
        text: qsTr("SIM cards unavailable")
        anchors.centerIn: parent
    }

    Flickable {
        anchors.fill: parent
        contentHeight: contentColumn.height + Theme.itemSpacingLarge * 2
        clip: true

        Column {
            id: contentColumn
            width: parent.width - Theme.itemSpacingLarge * 2
            anchors.horizontalCenter: parent.horizontalCenter
            y: Theme.itemSpacingLarge
            spacing: Theme.itemSpacingHuge

            Column {
                width: contentColumn.width
                visible: ofonoManager.modems.length > 1
                spacing: Theme.itemSpacingSmall

                Label {
                    width: parent.width
                    text: qsTr("Preferred SIM for calls")
                    font.capitalization: Font.AllUppercase
                    font.pixelSize: Theme.fontSizeSmall
                }

                Repeater {
                    model: ofonoManager.modems
                    delegate: ListViewItemWithActions {
                        width: contentColumn.width
                        label: qsTr("SIM %1").arg(index + 1)
                        description: registration.name
                        iconVisible: false
                        showNext: false
                        // Without a choice the dialer uses the first one
                        selected: ofonoManager.modems.indexOf(preferredModem.value) >= 0 ? modelData === preferredModem.value
                                                                                         : index === 0
                        onClicked: preferredModem.value = modelData

                        OfonoNetworkRegistration {
                            id: registration
                            modemPath: modelData
                        }
                    }
                }
            }

            Repeater {
                model: ofonoManager.modems
                delegate: SimCallSettings {
                    width: contentColumn.width
                    modemPath: modelData
                    title: ofonoManager.modems.length > 1 ? qsTr("SIM %1").arg(index + 1) : ""
                    onEditForwarding: (forwarding, kind, title) => {
                        forwardingDialog.forwarding = forwarding
                        forwardingDialog.kind = kind
                        forwardingDialog.headingText = title
                        forwardingNumber.text = forwarding[kind]
                        forwardingDialog.open()
                    }
                }
            }
        }
    }

    CustomDialog {
        id: forwardingDialog
        property QtObject forwarding
        // The property of OfonoCallForwarding to set, such as voiceBusy
        property string kind

        subLabelText: qsTr("Forward the calls to this number. Leave it empty to turn forwarding off.")
        acceptText: qsTr("Save")
        cancelText: qsTr("Cancel")
        content: TextField {
            id: forwardingNumber
            width: parent.width
            placeholderText: qsTr("Phone number")
            inputMethodHints: Qt.ImhDialableCharactersOnly
        }
        onAccepted: forwarding[kind] = forwardingNumber.text.trim()
    }
}
