import QtQuick
import org.kde.bluezqt as BluezQt

Item {
    readonly property var gestor: BluezQt.Manager
    readonly property bool disponible: gestor.adapters.length > 0
    readonly property bool activo: gestor.bluetoothOperational
    readonly property string estado: activo ? "Encendido" : "Apagado"
    function alternar() {
        const encender = !activo;
        gestor.bluetoothBlocked = !encender;
        for (let i = 0; i < gestor.adapters.length; ++i) gestor.adapters[i].powered = encender;
    }
}
