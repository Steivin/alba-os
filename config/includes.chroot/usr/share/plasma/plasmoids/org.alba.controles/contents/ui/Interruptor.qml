import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: caja
    property string nombre
    property var modulo: null
    readonly property bool puede: modulo ? modulo.disponible : false
    readonly property bool activo: puede && modulo.activo
    readonly property color tinta: activo ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor

    Layout.fillWidth: true
    Layout.preferredHeight: 66
    radius: 14
    color: activo ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, zona.containsMouse && puede ? 0.12 : 0.07)
    opacity: puede ? 1 : 0.55
    border { width: activeFocus ? 2 : 0; color: Kirigami.Theme.focusColor }
    activeFocusOnTab: puede
    Accessible.role: Accessible.CheckBox
    Accessible.name: nombre
    Accessible.checked: activo
    Keys.onSpacePressed: if (puede) modulo.alternar()

    Column {
        anchors { left: parent.left; right: parent.right; leftMargin: 15; rightMargin: 10; verticalCenter: parent.verticalCenter }
        Text { width: parent.width; elide: Text.ElideRight; text: caja.nombre; color: caja.tinta; font { family: "Instrument Sans"; pixelSize: 14; weight: Font.DemiBold } }
        Text { width: parent.width; elide: Text.ElideRight; text: caja.puede ? caja.modulo.estado : "No disponible"; color: caja.tinta; font { family: "Instrument Sans"; pixelSize: 13 } }
    }
    MouseArea { id: zona; anchors.fill: parent; hoverEnabled: true; enabled: caja.puede; onClicked: caja.modulo.alternar() }
}
