/*
 * Copyright 2015 Aleksi Suomalainen <suomalainen.aleksi@gmail.com>
 * Copyright (C) 2022-2023 Chupligin Sergey <neochapay@gmail.com>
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

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

import org.nemomobile.contacts 1.0
import org.nemomobile.qmlcontacts 1.0

import "../components"

Page {
    id: contactsPage

    // The dial pad that gets the number of a selected contact
    property Dialer dialer

    signal selectContact(string number)

    onSelectContact: function(number) {
        if (dialer) {
            dialer.dialerNumber = number
            main.pop()
        }
    }

    headerTools: HeaderToolsLayout {
        id: tools
        title: qsTr("Contacts")
        showBackButton: true;
    }

    // Only contacts with a number: each number is a row of the list
    PeopleModel {
        id: contactsModel
        requiredProperty: PeopleModel.PhoneNumberRequired
    }

    SearchBox {
        id: searchbox
        placeHolderText: qsTr("Search")
        anchors.top: parent.top
        width: parent.width
        onSearchTextChanged: {
            contactsModel.search(searchbox.searchText);
        }
        visible: contactsModel.count != 0 || searchbox.searchText.length > 0
    }

    ContactListWidget {
        id: contactsList

        anchors.top: searchbox.bottom
        width: parent.width
        anchors.bottom: parent.bottom
        clip: true

        model: contactsModel
        searching: searchbox.searchText.length > 0
        // One row per number of a contact, with the type of the number
        delegate: Column {
            id: contactRows
            width: contactsList.width

            required property Person person
            // The rows of the numbers, for the test steps
            property alias numbers: numberRepeater

            Repeater {
                id: numberRepeater
                model: contactRows.person.phoneDetails

                // As ContactListDelegate, which takes the contact from the model of the list
                ListViewItemWithActions {
                    id: contactItem
                    required property var modelData
                    width: contactRows.width
                    label: contactRows.person.displayLabel
                    description: contactsPage.numberType(modelData) === ""
                                 ? modelData.number
                                 : contactsPage.numberType(modelData) + ": " + modelData.number
                    showNext: false
                    iconDelegate: Component {
                        ContactAvatarImage {
                            width: parent.width
                            height: parent.height
                            contact: contactRows.person
                        }
                    }
                    onClicked: contactsPage.selectContact(modelData.number)
                }
            }
        }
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
}
