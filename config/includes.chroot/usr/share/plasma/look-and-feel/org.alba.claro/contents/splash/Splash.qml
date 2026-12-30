import QtQuick

Rectangle {
    id: raiz
    property int stage
    color: "#1d4d55"

    Image {
        anchors.centerIn: parent
        source: "file:///usr/share/plymouth/themes/alba/logo.png"
    }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.62
        width: 160; height: 4; radius: 2
        color: "#40ffffff"
        Rectangle {
            width: parent.width * Math.min(1, raiz.stage / 6)
            height: parent.height; radius: 2; color: "white"
            Behavior on width { NumberAnimation { duration: 250 } }
        }
    }
}
