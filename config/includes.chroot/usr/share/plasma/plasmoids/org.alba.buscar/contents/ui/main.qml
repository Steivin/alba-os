import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation
    P5Support.DataSource { id: orden; engine: "executable"; onNewData: source => disconnectSource(source) }
    fullRepresentation: Item {
        Layout.minimumWidth: 36; Layout.maximumWidth: 36
        Rectangle { anchors { fill: parent; margins: 3 } radius: 7; color: Kirigami.Theme.textColor; opacity: zona.containsMouse ? 0.08 : 0 }
        Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: "alba-lupa-symbolic" }
        MouseArea { id: zona; anchors.fill: parent; hoverEnabled: true; onClicked: orden.connectSource("krunner"); Accessible.name: "Buscar"; Accessible.role: Accessible.Button }
    }
}
