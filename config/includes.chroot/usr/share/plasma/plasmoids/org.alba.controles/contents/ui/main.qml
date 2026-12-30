import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.sessions as Sesiones
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: raiz
    toolTipMainText: "Controles rápidos"
    readonly property bool oscuro: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark

    P5Support.DataSource { id: orden; engine: "executable"; onNewData: source => disconnectSource(source) }
    Sesiones.SessionManagement { id: sesion }

    // Cada modulo se carga aparte: si uno falta, los demas siguen funcionando
    Loader { id: wifi; source: "Wifi.qml" }
    Loader { id: bt; source: "Bluetooth.qml" }
    Loader { id: silencio; source: "NoMolestar.qml" }
    Loader { id: volumen; source: "Volumen.qml" }
    Loader { id: brillo; source: "Brillo.qml" }

    compactRepresentation: Item {
        Layout.minimumWidth: 36; Layout.maximumWidth: 36
        Rectangle { anchors { fill: parent; margins: 3 } radius: 7; color: Kirigami.Theme.textColor; opacity: raiz.expanded ? 0.14 : zona.containsMouse ? 0.08 : 0 }
        Kirigami.Icon { anchors.centerIn: parent; width: 19; height: 19; source: "alba-controles-symbolic" }
        MouseArea { id: zona; anchors.fill: parent; hoverEnabled: true; onClicked: raiz.expanded = !raiz.expanded; Accessible.name: "Controles rápidos"; Accessible.role: Accessible.Button }
    }

    fullRepresentation: ColumnLayout {
        spacing: 16
        Layout.preferredWidth: 348; Layout.minimumWidth: 348; Layout.maximumWidth: 348
        Layout.preferredHeight: implicitHeight; Layout.minimumHeight: implicitHeight; Layout.maximumHeight: implicitHeight

        GridLayout {
            columns: 2; columnSpacing: 10; rowSpacing: 10
            Layout.margins: 12; Layout.bottomMargin: 0
            Interruptor { nombre: "Wi-Fi"; modulo: wifi.item }
            Interruptor { nombre: "Bluetooth"; modulo: bt.item }
            Interruptor { nombre: "No molestar"; modulo: silencio.item }
            Interruptor {
                nombre: "Modo oscuro"
                modulo: QtObject {
                    property bool disponible: true
                    property bool activo: raiz.oscuro
                    property string estado: activo ? "Activado" : "Desactivado"
                    function alternar() { orden.connectSource("plasma-apply-lookandfeel -a org.alba." + (raiz.oscuro ? "claro" : "oscuro")); }
                }
            }
        }
        Deslizador { nombre: "Brillo"; modulo: brillo.item }
        Deslizador { nombre: "Volumen"; modulo: volumen.item }
        PC.Button {
            Layout.fillWidth: true; Layout.margins: 12; Layout.topMargin: 0
            Layout.preferredHeight: 44
            text: "Bloquear pantalla"
            visible: sesion.canLock
            onClicked: { raiz.expanded = false; sesion.lock(); }
        }
    }
}
