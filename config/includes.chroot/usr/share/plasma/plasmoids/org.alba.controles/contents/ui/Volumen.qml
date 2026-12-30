import QtQuick
import org.kde.plasma.private.volume as Vol

Item {
    readonly property var salida: Vol.PreferredDevice.sink
    readonly property bool disponible: salida !== null && salida !== undefined
    readonly property int valor: disponible ? (salida.muted ? 0 : Math.round(salida.volume / Vol.PulseAudio.NormalVolume * 100)) : 0
    function poner(v) {
        if (!disponible) return;
        salida.volume = Math.round(v / 100 * Vol.PulseAudio.NormalVolume);
        salida.muted = v === 0;
    }
}
