import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.private.kicker as Kicker

// Cuadricula de apps a pantalla completa
Kicker.DashboardWindow {
    id: ventana
    property Item anfitrion
    readonly property int columnas: Math.max(3, Math.min(6, Math.floor(width / 200)))

    // Esta ventana espera el color ya multiplicado por su transparencia
    readonly property color tono: Kirigami.Theme.backgroundColor
    readonly property real velo: 0.6
    backgroundColor: Qt.rgba(tono.r * velo, tono.g * velo, tono.b * velo, velo)
    keyEventProxy: campo
    onKeyEscapePressed: campo.text !== "" ? campo.text = "" : toggle()
    onVisibleChanged: { campo.text = ""; lista.currentIndex = 0; lista.positionViewAtBeginning(); }

    function abrir(i) {
        if (i < 0 || i >= filtro.count) return;
        filtro.sourceModel.trigger(filtro.mapToSource(filtro.index(i, 0)).row, "", null);
        toggle();
    }

    mainItem: Item {
        anchors.fill: parent
        Kicker.RootModel {
            id: raizModelo
            autoPopulate: false
            appletInterface: ventana.anfitrion
            flat: true
            sorted: true
            showSeparators: false
            showAllApps: true
            showAllAppsCategorized: false
            showTopLevelItems: false
            showRecentApps: false
            showRecentDocs: false
            onCountChanged: filtro.sourceModel = raizModelo.modelForRow(0)
            Component.onCompleted: refresh()
        }
        KItemModels.KSortFilterProxyModel {
            id: filtro
            filterRoleName: "display"
            filterString: campo.text
            filterCaseSensitivity: Qt.CaseInsensitive
        }

        MouseArea { anchors.fill: parent; onClicked: ventana.toggle() }

        Rectangle {
            id: caja
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.07
            width: 340; height: 44; radius: 14
            color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.75)
            border { width: 1; color: Qt.alpha(Kirigami.Theme.textColor, 0.12) }
            Kirigami.Icon { source: "search"; width: 20; height: 20; anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } }
            Text { anchors { left: campo.left; verticalCenter: parent.verticalCenter } visible: campo.text === ""; text: "Buscar apps"; color: Kirigami.Theme.disabledTextColor; font: campo.font }
            TextInput {
                id: campo
                anchors { fill: parent; leftMargin: 44; rightMargin: 14 }
                verticalAlignment: TextInput.AlignVCenter
                focus: true; clip: true
                color: Kirigami.Theme.textColor
                font { family: "Instrument Sans"; pixelSize: 16 }
                onTextChanged: lista.currentIndex = 0
                Keys.onReturnPressed: ventana.abrir(lista.currentIndex)
                Keys.onEnterPressed: ventana.abrir(lista.currentIndex)
                Keys.onDownPressed: lista.moveCurrentIndexDown()
                Keys.onUpPressed: lista.moveCurrentIndexUp()
                Keys.onRightPressed: lista.moveCurrentIndexRight()
                Keys.onLeftPressed: lista.moveCurrentIndexLeft()
            }
        }

        GridView {
            id: lista
            anchors { top: caja.bottom; topMargin: 36; bottom: parent.bottom; bottomMargin: 30; horizontalCenter: parent.horizontalCenter }
            width: cellWidth * ventana.columnas
            cellWidth: 190; cellHeight: 166
            clip: true
            model: filtro
            delegate: Item {
                id: celda
                required property int index
                required property var model
                width: lista.cellWidth; height: lista.cellHeight
                Rectangle {
                    anchors { fill: parent; margins: 6 }
                    radius: 22
                    color: Kirigami.Theme.textColor
                    opacity: celda.GridView.isCurrentItem && campo.text !== "" ? 0.12 : toque.containsMouse ? 0.07 : 0
                }
                Kirigami.Icon {
                    id: ico
                    source: celda.model.decoration
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 16 }
                    width: 92; height: 92
                    scale: toque.pressed ? 0.94 : 1
                }
                Text {
                    anchors { top: ico.bottom; topMargin: 8; left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10 }
                    text: celda.model.display
                    horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                    color: Kirigami.Theme.textColor
                    font { family: "Instrument Sans"; pixelSize: 16; weight: Font.Medium }
                }
                MouseArea { id: toque; anchors.fill: parent; hoverEnabled: true; onClicked: ventana.abrir(celda.index) }
            }
        }
        Text {
            anchors.centerIn: parent
            visible: lista.count === 0
            text: "No hay apps con ese nombre."
            color: Kirigami.Theme.textColor
            font { family: "Instrument Sans"; pixelSize: 18 }
        }
    }
}
