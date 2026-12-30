import QtQuick
import org.kde.plasma.workspace.dbus as DBus

Item {
    id: brillo
    property int maximo: 0
    property int actual: 0
    readonly property bool disponible: maximo > 0
    readonly property int valor: maximo > 0 ? Math.round(actual / maximo * 100) : 0
    function llamar(m, args) {
        return DBus.SessionBus.asyncCall({
            service: "org.kde.Solid.PowerManagement", path: "/org/kde/Solid/PowerManagement/Actions/BrightnessControl",
            iface: "org.kde.Solid.PowerManagement.Actions.BrightnessControl", member: m, arguments: args || [], signature: args ? "(i)" : "()"
        });
    }
    function poner(v) { actual = Math.max(1, Math.round(v / 100 * maximo)); llamar("setBrightness", [new DBus.int32(actual)]); }
    function leer() {
        const a = llamar("brightnessMax");
        a.finished.connect(() => {
            if (a.isError) return;
            brillo.maximo = Number(a.value);
            const b = llamar("brightness");
            b.finished.connect(() => { if (!b.isError) brillo.actual = Number(b.value); });
        });
    }
    Timer { interval: 3000; running: true; onTriggered: brillo.leer() }
}
