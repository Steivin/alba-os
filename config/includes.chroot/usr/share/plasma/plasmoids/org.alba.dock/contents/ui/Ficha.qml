import QtQuick
import org.kde.kirigami as Kirigami

// Un icono del dock: aumenta desde la base y muestra su nombre encima
Item {
    id: ficha
    property real escala: 1
    property var icono
    property string nombre: ""
    property bool abierta: false
    property bool activa: false
    property bool aviso: false
    property bool arrancando: false
    signal pulsada()
    signal medio()
    signal menuPedido()

    width: 64 * escala; height: 78
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: nombre
    Keys.onReturnPressed: pulsada()
    Keys.onSpacePressed: pulsada()

    // Se dibuja una vez en grande y solo se escala: barato para la grafica
    Kirigami.Icon {
        id: dibujo
        source: ficha.icono
        width: 82; height: 82
        smooth: true
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 10 }
        transformOrigin: Item.Bottom
        scale: ficha.escala * 58 / 82 * (zona.pressed ? 0.94 : 1)
        opacity: zona.pressed ? 0.8 : 1
        SequentialAnimation on anchors.bottomMargin {
            running: ficha.arrancando && Kirigami.Units.longDuration >= 80
            loops: 6
            alwaysRunToEnd: true
            NumberAnimation { to: 24; duration: 260; easing.type: Easing.OutQuad }
            NumberAnimation { to: 10; duration: 260; easing.type: Easing.InQuad }
        }
    }
    Rectangle {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4 }
        width: ficha.activa ? 14 : 5; height: 5; radius: 2.5
        visible: ficha.abierta
        color: ficha.aviso ? "#d63f26" : Kirigami.Theme.textColor
        opacity: 0.85
    }
    Rectangle {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 13 + 58 * ficha.escala }
        width: letra.width + 20; height: letra.height + 6; radius: 7
        color: Kirigami.Theme.backgroundColor
        border { width: 1; color: Qt.alpha(Kirigami.Theme.textColor, 0.14) }
        visible: (zona.containsMouse || ficha.activeFocus) && ficha.nombre !== ""
        Text { id: letra; anchors.centerIn: parent; text: ficha.nombre; color: Kirigami.Theme.textColor; font { family: "Instrument Sans"; pixelSize: 13; weight: Font.Medium } }
    }
    MouseArea {
        id: zona
        anchors { fill: parent; topMargin: -26 * (ficha.escala - 1) / 0.42 }
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: raton => raton.button === Qt.RightButton ? ficha.menuPedido() : raton.button === Qt.MiddleButton ? ficha.medio() : ficha.pulsada()
    }
}
