import QtQuick
import org.kde.plasma.networkmanagement as NM

Item {
    readonly property bool disponible: aparatos.wirelessDeviceAvailable
    readonly property bool activo: conexiones.wirelessEnabled
    readonly property string estado: activo ? "Activado" : "Apagado"
    function alternar() { manejador.enableWireless(!activo); }
    NM.AvailableDevices { id: aparatos }
    NM.EnabledConnections { id: conexiones }
    NM.Handler { id: manejador }
}
