import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: caja
    property string nombre
    property var modulo: null
    visible: modulo ? modulo.disponible : false
    Layout.fillWidth: true
    Layout.leftMargin: 14; Layout.rightMargin: 14
    spacing: 4
    Text { text: caja.nombre; color: Kirigami.Theme.textColor; font { family: "Instrument Sans"; pixelSize: 14; weight: Font.Medium } }
    PC.Slider {
        Layout.fillWidth: true
        from: 0; to: 100; stepSize: 1
        value: caja.modulo ? caja.modulo.valor : 0
        onMoved: caja.modulo.poner(value)
        Accessible.name: caja.nombre
    }
}
