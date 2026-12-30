import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.sessions as Sesiones
import org.kde.kirigami as Kirigami
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: raiz
    preferredRepresentation: fullRepresentation

    property string app: "Escritorio"
    function mirar() {
        const t = tareas.activeTask;
        const n = t.valid ? tareas.data(t, TaskManager.AbstractTasksModel.AppName) : "";
        app = n ? n : "Escritorio";
    }
    TaskManager.TasksModel {
        id: tareas
        groupMode: TaskManager.TasksModel.GroupDisabled
        onActiveTaskChanged: raiz.mirar()
        Component.onCompleted: raiz.mirar()
    }
    Sesiones.SessionManagement { id: sesion }
    P5Support.DataSource { id: orden; engine: "executable"; onNewData: source => disconnectSource(source) }

    fullRepresentation: RowLayout {
        spacing: 2
        Layout.minimumWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Item {
            id: boton
            Layout.fillHeight: true
            Layout.preferredWidth: 42
            Rectangle { anchors { fill: parent; margins: 3 } radius: 7; color: Kirigami.Theme.textColor; opacity: menu.status === PlasmaExtras.Menu.Open ? 0.14 : zona.containsMouse ? 0.08 : 0 }
            Kirigami.Icon { anchors.centerIn: parent; width: 22; height: 22; source: "alba-symbolic" }
            MouseArea { id: zona; anchors.fill: parent; hoverEnabled: true; onPressed: menu.openRelative(); Accessible.name: "Menú de Alba"; Accessible.role: Accessible.Button }
        }
        Text {
            Layout.leftMargin: 4; Layout.rightMargin: 6
            text: raiz.app
            color: Kirigami.Theme.textColor
            font { family: "Instrument Sans"; pixelSize: 14; weight: Font.DemiBold }
        }
        PlasmaExtras.Menu {
            id: menu
            visualParent: boton
            placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
            PlasmaExtras.MenuItem { text: "Acerca de este equipo"; icon: "computer"; onClicked: orden.connectSource("systemsettings kcm_about-distro") }
            PlasmaExtras.MenuItem { text: "Ajustes del sistema"; icon: "preferences-system"; onClicked: orden.connectSource("systemsettings") }
            PlasmaExtras.MenuItem { text: "Tienda de apps"; icon: "plasmadiscover"; onClicked: orden.connectSource("plasma-discover") }
            PlasmaExtras.MenuItem { separator: true }
            PlasmaExtras.MenuItem { text: "Bloquear pantalla"; icon: "system-lock-screen"; visible: sesion.canLock; onClicked: sesion.lock() }
            PlasmaExtras.MenuItem { text: "Suspender"; icon: "system-suspend"; visible: sesion.canSuspend; onClicked: sesion.suspend() }
            PlasmaExtras.MenuItem { text: "Cerrar sesión"; icon: "system-log-out"; visible: sesion.canLogout; onClicked: sesion.requestLogout() }
            PlasmaExtras.MenuItem { text: "Reiniciar"; icon: "system-reboot"; visible: sesion.canReboot; onClicked: sesion.requestReboot() }
            PlasmaExtras.MenuItem { text: "Apagar"; icon: "system-shutdown"; visible: sesion.canShutdown; onClicked: sesion.requestShutdown() }
        }
    }
}
