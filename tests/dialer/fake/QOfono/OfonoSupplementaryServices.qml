// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

QtObject {
    property string modemPath
    property string state: "idle"
    signal ussdResponse(string response)
    signal notificationReceived(string message)
    signal requestReceived(string message)
    function initiate(code) {}
    function respond(reply) {}
    function cancel() {}
}
