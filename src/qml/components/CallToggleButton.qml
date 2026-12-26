// SPDX-License-Identifier: LGPL-2.1-or-later
import QtQuick
import QtQuick.Controls

import Nemo
import Nemo.Controls

// A round button of the call screen: icon in a circle, label under it, the circle in the accent color while on
AbstractButton {
    id: control
    property string iconName

    implicitWidth: Theme.itemHeightExtraLarge * 1.5
    implicitHeight: circle.height + Theme.itemSpacingSmall + label.implicitHeight
    opacity: control.enabled ? 1.0 : 0.4

    contentItem: Item {
        Rectangle {
            id: circle
            anchors.horizontalCenter: parent.horizontalCenter
            width: Theme.itemHeightExtraLarge
            height: width
            radius: width / 2
            color: control.checked ? Theme.accentColor : (control.pressed ? Theme.fillColor : Theme.fillDarkColor)

            NemoIcon {
                anchors.centerIn: parent
                width: parent.width / 2
                height: width
                sourceSize.width: width
                sourceSize.height: height
                fillMode: Image.PreserveAspectFit
                source: "image://theme/" + control.iconName
                color: Theme.textColor
            }
        }

        Label {
            id: label
            anchors.top: circle.bottom
            anchors.topMargin: Theme.itemSpacingSmall
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: control.text
            font.pointSize: Theme.fontSizeSmall
            color: Theme.textColor
        }
    }
}
