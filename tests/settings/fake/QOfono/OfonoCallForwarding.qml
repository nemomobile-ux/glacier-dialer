// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick

// The network accepts every change at once
QtObject {
    property string modemPath
    property bool valid: true
    property bool ready: true
    property string voiceUnconditional
    property string voiceBusy
    property string voiceNoReply
    property int voiceNoReplyTimeout: 20
    property string voiceNotReachable

    signal voiceUnconditionalComplete(bool success)
    signal voiceBusyComplete(bool success)
    signal voiceNoReplyComplete(bool success)
    signal voiceNoReplyTimeoutComplete(bool success)
    signal voiceNotReachableComplete(bool success)
    signal getPropertiesFailed()

    onVoiceUnconditionalChanged: voiceUnconditionalComplete(true)
    onVoiceBusyChanged: voiceBusyComplete(true)
    onVoiceNoReplyChanged: voiceNoReplyComplete(true)
    onVoiceNoReplyTimeoutChanged: voiceNoReplyTimeoutComplete(true)
    onVoiceNotReachableChanged: voiceNotReachableComplete(true)
}
