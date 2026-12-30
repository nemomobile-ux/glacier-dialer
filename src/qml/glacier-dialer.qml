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
import QtQuick.Window

import Nemo
import Nemo.Controls
import Nemo.Configuration

import org.nemomobile.voicecall 1.0
import org.nemomobile.contacts 1.0
import org.nemomobile.commhistory 1.0
import QOfono 0.2

import "pages"
import "components"

ApplicationWindow
{
    id: main
    initialPage: DialerPage {
        id: pageItem
    }

    property Person activeVoiceCallPerson
    property string activationReason: 'invoked'
    property bool speedDialEditor: false
    property alias page: pageItem

    OfonoManager {
        id: ofonoManager
    }
    ConfigurationValue {
        id: preferredModemValue
        key: "/home/glacier/dialer/preferredModem"
        defaultValue: ""
    }
    // The modems and the SIM chosen in the Phone settings; the UI steps put stand-ins here
    property var modems: ofonoManager.modems
    property string preferredModem: preferredModemValue.value
    // Without a choice voicecall calls with its first modem
    readonly property string callModem: modems.indexOf(preferredModem) >= 0 ? preferredModem : ""

    VoiceCallManager {
        id: telephone
        modemPath: main.callModem
        onActiveVoiceCallChanged: {
            if(activeVoiceCall) {
                main.push(Qt.resolvedUrl("pages/CallView.qml"),{"telephone": telephone, "immediate": true})
                if(!main.visible)
                {
                    main.activationReason = "activeVoiceCallChanged"
                    main.showFullScreen()
                } else {
                    main.raise()
                }
            } else {
                main.pageStack.pop()
                main.activeVoiceCallPerson = null
                main.hide();
            }
        }
    }

    // DBusAdaptor::showDialPad calls it, for example for the call button of glacier-contacts when no modem can call
    function showDialPad(number) {
        if (telephone.activeVoiceCall) {
            return
        }
        main.pageStack.pop(null)
        main.page.dialerNumber = number
    }

    // VoicecallUiAdaptor::dial calls it for the call actions of commhistoryd's notifications. Without a modem nothing
    // can call: the number goes to the dial pad, as with a tel: link.
    function callNumber(number) {
        if (telephone.activeVoiceCall) {
            return
        }
        if (telephone.defaultProviderId === "") {
            showDialPad(number)
        } else {
            telephone.dial(telephone.defaultProviderId, Person.normalizePhoneNumber(number))
        }
    }

    // CallHistoryAdaptor::launch calls it for the missed call notification
    function openCallHistory() {
        if (telephone.activeVoiceCall) {
            return
        }
        main.pageStack.pop(null)
        main.push(Qt.resolvedUrl("pages/CallLogPage.qml"))
    }

    function secondsToTimeString(seconds) {
        var h = Math.floor(seconds / 3600);
        var m = Math.floor((seconds - (h * 3600)) / 60);
        var s = Math.floor(seconds - h * 3600 - m * 60);
        if (h < 10) h = '0' + h;
        if (m < 10) m = '0' + m;
        if (s < 10) s = '0' + s;
        return h + ':' + m + ':' + s;
    }
    PeopleModel {
        id: peopleModel
        filterType: PeopleModel.FilterAll
    }
    CommCallModel {
        id: commCallModel
        groupBy: CommCallModel.GroupByContact
        resolveContacts: true
    }
}


