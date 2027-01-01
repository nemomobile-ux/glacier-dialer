// SPDX-License-Identifier: LGPL-2.1-or-later
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls
import Nemo.Dialogs

import org.nemomobile.contacts 1.0
import org.nemomobile.qmlcontacts 1.0

import "../components"

// The favorite contacts with a number; a tap puts the number on the dial pad
Page {
    id: favoritesPage

    // The dial pad that gets the number of a selected contact
    property Dialer dialer

    function selectNumber(number) {
        dialer.dialerNumber = number
        main.pop()
    }

    // Mobile, Home or Work, as the address book has it; empty for a number without a type
    function numberType(phoneDetail) {
        if (phoneDetail.subTypes.indexOf(Person.PhoneSubTypeMobile) >= 0) {
            return qsTr("Mobile")
        }
        if (phoneDetail.label === Person.HomeLabel) {
            return qsTr("Home")
        }
        if (phoneDetail.label === Person.WorkLabel) {
            return qsTr("Work")
        }
        return ""
    }

    headerTools: HeaderToolsLayout {
        title: qsTr("Favorites")
        showBackButton: true
    }

    PeopleModel {
        id: favoritesModel
        filterType: PeopleModel.FilterFavorites
        // After filterType: setting the filter type drops the required property when the cache is populated
        Component.onCompleted: requiredProperty = PeopleModel.PhoneNumberRequired
    }

    GridView {
        id: favoritesGrid
        anchors.fill: parent
        model: favoritesModel
        cellWidth: width / Math.max(1, Math.floor(width / Theme.itemWidthSmall))
        cellHeight: Theme.itemHeightHuge + Theme.itemHeightExtraSmall

        delegate: MouseArea {
            id: favoriteItem
            required property Person person
            width: favoritesGrid.cellWidth
            height: favoritesGrid.cellHeight
            onClicked: {
                if (person.phoneDetails.length === 1) {
                    favoritesPage.selectNumber(person.phoneDetails[0].number)
                } else {
                    numberDialog.person = person
                    numberDialog.selectedIndex = 0
                    numberDialog.open()
                }
            }

            ContactAvatarImage {
                id: avatar
                anchors.horizontalCenter: parent.horizontalCenter
                y: Theme.itemSpacingSmall
                width: Theme.itemHeightHuge - Theme.itemSpacingSmall
                height: width
                contact: favoriteItem.person
            }

            Label {
                anchors.top: avatar.bottom
                anchors.topMargin: Theme.itemSpacingExtraSmall
                width: parent.width - Theme.itemSpacingSmall
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: favoriteItem.person.displayLabel
                font.pixelSize: Theme.fontSizeSmall
                color: favoriteItem.pressed ? Theme.accentColor : Theme.textColor
            }
        }
    }

    Label {
        id: noFavorites
        anchors.centerIn: parent
        width: parent.width - 2 * Theme.itemSpacingLarge
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        visible: favoritesGrid.count === 0
        text: qsTr("No favorites. Mark a contact as a favorite in Contacts.")
    }

    // A contact with several numbers: choose one
    SelectionDialog {
        id: numberDialog
        property Person person
        parent: main.pageStack.parent
        headingText: person ? person.displayLabel : ""
        cancelText: qsTr("Cancel")
        acceptText: qsTr("Select")
        model: person ? person.phoneDetails : []
        delegate: Component {
            ListViewItemWithActions {
                required property var modelData
                required property int index
                label: favoritesPage.numberType(modelData) === "" ? modelData.number
                                                                  : favoritesPage.numberType(modelData)
                description: favoritesPage.numberType(modelData) === "" ? "" : modelData.number
                showNext: false
                iconVisible: false
                selected: numberDialog.selectedIndex === index
                onClicked: numberDialog.selectedIndex = index
            }
        }
        onAccepted: favoritesPage.selectNumber(person.phoneDetails[selectedIndex].number)
    }
}
