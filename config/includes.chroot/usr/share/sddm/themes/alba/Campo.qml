import QtQuick

FocusScope {
    id: campo
    property alias text: entrada.text
    property bool secreto: false
    property string pista: ""
    signal aceptado()
    readonly property real u: raiz.u
    width: 340 * u; height: 56 * u

    Rectangle {
        anchors.fill: parent; radius: 18 * campo.u; color: "#fbfcfc"
        border { width: entrada.activeFocus ? 2 : 0; color: "#7cc3cc" }
    }
    Text {
        anchors { left: parent.left; leftMargin: 22 * campo.u; verticalCenter: parent.verticalCenter }
        visible: entrada.text === ""; text: campo.pista; color: "#52636a"
        font { family: "Instrument Sans"; pixelSize: 17 * campo.u }
    }
    TextInput {
        id: entrada
        focus: true; clip: true
        anchors { fill: parent; leftMargin: 22 * campo.u; rightMargin: 62 * campo.u }
        verticalAlignment: TextInput.AlignVCenter
        echoMode: campo.secreto ? TextInput.Password : TextInput.Normal
        color: "#1b2a30"; selectionColor: "#1f6f78"; selectedTextColor: "white"
        font { family: "Instrument Sans"; pixelSize: 17 * campo.u }
        onAccepted: campo.aceptado()
    }
}
