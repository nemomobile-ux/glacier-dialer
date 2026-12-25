/*
 * Copyright 2014 Aleksi Suomalainen <suomalainen.aleksi@gmail.com>
 * Copyright 2018-2023 Chupligin Sergey <neochapay@gmail.com>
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
import org.nemomobile.commhistory 1.0
import org.nemomobile.qmlcontacts 1.0

import "../components"

Page {
    id: callLogPage
    headerTools: HeaderToolsLayout {
        id: tools
        title: qsTr("Call log")
        showBackButton: true;

        tools: [
        ]
    }

    MessagesInterface { id: messagesInterface }
    ContactsInterface { id: contactsInterface }


    ListView {
        id: historyList
        anchors.fill: parent
        clip: true
        model: commCallModel
        delegate: ListViewItemWithActions {
            id: callLogItem
            property Person contact
            readonly property string callType: model.isMissedCall ? qsTr("Missed")
                                               : model.direction === CommCallModel.Inbound ? qsTr("Received")
                                               : qsTr("Dialed")
            readonly property color callTypeColor: model.isMissedCall ? Theme.destructiveColor
                                                   : model.direction === CommCallModel.Inbound
                                                     ? Theme.colorToTheme("#2e9e44")
                                                     : Theme.colorToTheme("#2f7de1")

            showNext: false

            contact: model.contactIds.length ? peopleModel.personById(model.contactIds[0]) : null
            label: contact ? contact.displayLabel : model.remoteUid

            // The call type icon at text height and its name, in the color of the call type
            description: "<img src=\"%1?%2\" width=\"%3\" height=\"%3\" align=\"middle\"> <font color=\"%2\">%4</font> • "
                         .arg(icon).arg(callTypeColor).arg(Theme.fontSizeTiny).arg(callType)
                         + refreshTimestamp(model.startTime)
                         + (model.isMissedCall ? "" : " • " +secondsToTimeString((model.endTime.getTime() - model.startTime.getTime()) / 1000))
//            + secondsToTimeString((model.endTime.getTime() - model.startTime.getTime()) / 1000)
                actions:[
                    ActionButton {
                        iconSource: "image://theme/comment"
                        onClicked: {
                            messagesInterface.startConversation(telephone.defaultProviderId, model.remoteUid)
                        }
                    },
                    ActionButton {
                        iconSource: "image://theme/address-card"
                        onClicked: {
                            if (contact) {
                                contactsInterface.showContact(contact.id)
                            } else {
                                contactsInterface.createContact(model.remoteUid)
                            }
                        }
                    }
                ]


            icon: model.isMissedCall
            ? "image://theme/glacier-dialer-phone-missed"
                  : (
                        (model.direction === CommCallModel.Inbound)
                        ? "image://theme/glacier-dialer-phone-in"
                        : "image://theme/glacier-dialer-phone-out"
                        )

            // The contact in a circle, as in glacier-contacts
            iconDelegate: Component {
                ContactAvatarImage {
                    objectName: "callLogAvatar"
                    width: parent.width
                    height: parent.height
                    contact: callLogItem.contact
                }
            }

            onClicked: {
                telephone.dial(telephone.defaultProviderId, model.remoteUid)
            }
        }
    }

    Label{
        id: emptyHistory
        text: qsTr("Call journal empty")
        anchors.centerIn: parent
        visible: historyList.count == 0
    }

    function refreshTimestamp(time) {
        var timeAgo;

        var seconds = Math.floor((new Date() - time) / 1000)
        var years = Math.floor(seconds / (365*24*60*60))
        var months = Math.floor(seconds / (30*24*60*60))
        var days = Math.floor(seconds / (24*60*60))
        var hours = Math.floor(seconds / (60*60))
        var minutes = Math.floor(seconds / 60)

        if (years >= 1) {
            timeAgo = qsTr("%n year(s) ago", "refreshTimestamp", years)
        }else if (months >= 1) {
            timeAgo = qsTr("%n month(s) ago", "refreshTimestamp", months)
        }else if (days >= 1) {
            timeAgo = qsTr("%n day(s) ago", "refreshTimestamp", days)
        }else if (hours >= 1) {
            timeAgo = qsTr("%n hour(s) ago", "refreshTimestamp", hours)
        } else if (minutes >= 1) {
            timeAgo = qsTr("%n minute(s) ago", "refreshTimestamp", minutes)
        } else {
            timeAgo = qsTr("Just now")
        }
        return timeAgo;
    }
}
