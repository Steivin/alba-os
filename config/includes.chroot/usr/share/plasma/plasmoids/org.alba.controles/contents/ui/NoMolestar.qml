import QtQuick
import org.kde.notificationmanager as Avisos

Item {
    property date ahora: new Date()
    readonly property bool disponible: true
    readonly property bool activo: { const t = ajustes.notificationsInhibitedUntil; return !isNaN(t.getTime()) && t > ahora; }
    readonly property string estado: activo ? "Activado" : "Desactivado"
    function alternar() {
        ahora = new Date();
        if (activo) {
            ajustes.notificationsInhibitedUntil = undefined;
            ajustes.revokeApplicationInhibitions();
        } else {
            const d = new Date(); d.setFullYear(d.getFullYear() + 1);
            ajustes.notificationsInhibitedUntil = d;
        }
        ajustes.save();
    }
    Avisos.Settings { id: ajustes }
}
