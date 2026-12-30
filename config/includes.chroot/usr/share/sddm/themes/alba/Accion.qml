import QtQuick

Rectangle {
    id: accion
    property string rotulo: ""
    signal pulsado()
    width: letra.width + 28 * raiz.u; height: 44 * raiz.u; radius: 12 * raiz.u
    color: zona.containsMouse || activeFocus ? "#33ffffff" : "transparent"
    activeFocusOnTab: true
    Keys.onReturnPressed: pulsado()
    Keys.onSpacePressed: pulsado()
    Text { id: letra; anchors.centerIn: parent; text: accion.rotulo; color: "white"; font { family: "Instrument Sans"; pixelSize: 15 * raiz.u; weight: Font.Medium } }
    MouseArea { id: zona; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: accion.pulsado() }
}
