import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: raiz

    readonly property int celda: 64          // ancho de cada icono en reposo
    readonly property real crece: 0.42       // cuanto aumenta el icono bajo el cursor
    readonly property int alto: 78           // alto del dock
    readonly property int total: tareas.count + 2
    // En el nivel ligero las animaciones son casi nulas: sin aumento
    readonly property bool conAumento: Kirigami.Units.longDuration >= 80

    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // El dock dibuja su propio fondo para que los iconos puedan sobresalir
    function quitarFondo() {
        if (Plasmoid.containment) Plasmoid.containment.backgroundHints = PlasmaCore.Types.NoBackground;
    }
    Component.onCompleted: quitarFondo()

    P5Support.DataSource {
        id: orden
        engine: "executable"
        onNewData: source => disconnectSource(source)
    }

    TaskManager.VirtualDesktopInfo { id: escritorioVirtual }
    TaskManager.ActivityInfo { id: actividad }
    TaskManager.TasksModel {
        id: tareas
        virtualDesktop: escritorioVirtual.currentDesktop
        activity: actividad.currentActivity
        filterByVirtualDesktop: true
        filterByActivity: true
        sortMode: TaskManager.TasksModel.SortManual
        groupMode: TaskManager.TasksModel.GroupApplications
        groupInline: false
        hideActivatedLaunchers: true
        launchInPlace: true
        separateLaunchers: false
        onLauncherListChanged: Plasmoid.configuration.launchers = launcherList
        Component.onCompleted: { launcherList = Plasmoid.configuration.launchers; }
    }

    function activar(i, m) {
        const idx = tareas.makeModelIndex(i);
        if (m.IsGroupParent) {
            // Varias ventanas: pasa a la siguiente
            const n = tareas.rowCount(idx);
            let sig = 0;
            for (let j = 0; j < n; ++j) {
                if (tareas.data(tareas.makeModelIndex(i, j), TaskManager.AbstractTasksModel.IsActive)) sig = (j + 1) % n;
            }
            tareas.requestActivate(tareas.makeModelIndex(i, sig));
        } else if (m.IsActive) tareas.requestToggleMinimized(idx);
        else tareas.requestActivate(idx);
    }

    Apps { id: apps; anfitrion: raiz }

    fullRepresentation: Item {
        id: vista
        Layout.preferredWidth: raiz.total * raiz.celda + raiz.celda * 2.6
        Layout.minimumWidth: Layout.preferredWidth
        Layout.maximumWidth: Layout.preferredWidth
        Layout.fillHeight: true

        property real raton: 0
        property real fuerza: 0
        Behavior on fuerza { NumberAnimation { duration: Kirigami.Units.shortDuration * 1.4; easing.type: Easing.OutCubic } }

        function escala(pos) {
            if (fuerza === 0) return 1;
            const centro = (width - raiz.total * raiz.celda) / 2 + (pos + 0.5) * raiz.celda;
            const d = Math.abs(raton - centro) / (raiz.celda * 2.3);
            return d >= 1 ? 1 : 1 + raiz.crece * fuerza * (0.5 + 0.5 * Math.cos(Math.PI * d));
        }

        HoverHandler {
            id: encima
            onPointChanged: if (hovered) vista.raton = point.position.x
            onHoveredChanged: vista.fuerza = hovered && raiz.conAumento ? 1 : 0
        }

        Rectangle {
            id: fondo
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }
            width: fila.width + 18; height: raiz.alto; radius: 24
            color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.62)
            border { width: 1; color: Qt.rgba(1, 1, 1, Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Light ? 0.55 : 0.16) }
        }

        Row {
            id: fila
            anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter }

            Ficha {
                escala: vista.escala(0); icono: "alba-apps"; nombre: "Todas las apps"
                onPulsada: apps.toggle()
            }
            Repeater {
                id: iconos
                model: tareas
                delegate: Ficha {
                    required property int index
                    required property var model
                    escala: vista.escala(index + 1)
                    icono: model.decoration
                    nombre: model.AppName || model.display || ""
                    abierta: model.IsWindow === true || model.IsGroupParent === true
                    activa: model.IsActive === true
                    aviso: model.IsDemandingAttention === true
                    arrancando: model.IsStartup === true
                    onPulsada: raiz.activar(index, model)
                    onMedio: tareas.requestNewInstance(tareas.makeModelIndex(index))
                    onMenuPedido: { menu.fila_ = index; menu.datos = model; menu.visualParent = this; menu.openRelative(); }
                }
            }
            Ficha {
                escala: vista.escala(raiz.total - 1); icono: "user-trash"; nombre: "Papelera"
                onPulsada: orden.connectSource("dolphin trash:/")
            }
        }

        PlasmaExtras.Menu {
            id: menu
            property int fila_: -1
            property var datos: null
            readonly property string url: datos ? String(datos.LauncherUrlWithoutIcon) : ""
            readonly property bool fija: url !== "" && tareas.launcherPosition(url) !== -1
            placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup
            PlasmaExtras.MenuItem { text: "Abrir ventana nueva"; icon: "window-new"; onClicked: tareas.requestNewInstance(tareas.makeModelIndex(menu.fila_)) }
            PlasmaExtras.MenuItem {
                text: menu.fija ? "Quitar del dock" : "Mantener en el dock"
                icon: menu.fija ? "window-unpin" : "window-pin"
                visible: menu.url !== ""
                onClicked: menu.fija ? tareas.requestRemoveLauncher(menu.url) : tareas.requestAddLauncher(menu.url)
            }
            PlasmaExtras.MenuItem { separator: true; visible: cerrar.visible }
            PlasmaExtras.MenuItem {
                id: cerrar
                text: "Cerrar"; icon: "window-close"
                visible: menu.datos ? menu.datos.IsWindow === true || menu.datos.IsGroupParent === true : false
                onClicked: tareas.requestClose(tareas.makeModelIndex(menu.fila_))
            }
        }
    }
}
