import QtQuick

Item {
    id: raiz
    width: 1600; height: 900
    readonly property real u: Math.max(0.7, Math.min(width / 1600, height / 900))
    property int usuario: Math.max(0, userModel.lastIndex)
    property int sesion: Math.max(0, sessionModel.lastIndex)
    property string aviso: ""

    LayoutMirroring.enabled: false

    Image { anchors.fill: parent; source: config.background; fillMode: Image.PreserveAspectCrop }

    // Reloj
    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: raiz.height * 0.10
        spacing: 6 * raiz.u
        Text {
            id: hora
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#1b2a30"
            font { family: "Instrument Sans"; pixelSize: 132 * raiz.u; weight: Font.Medium; letterSpacing: -5 * raiz.u }
        }
        Text {
            id: fecha
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#1b2a30"
            font { family: "Instrument Sans"; pixelSize: 24 * raiz.u; weight: Font.Medium }
        }
    }
    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var d = new Date();
            hora.text = Qt.formatTime(d, "HH:mm");
            fecha.text = d.toLocaleDateString(Qt.locale(), "dddd d 'de' MMMM");
        }
    }

    function entrar() {
        aviso = "";
        sddm.login(nombre.visible ? nombre.text : lista.itemAt(usuario).cuenta, clave.text, sesion);
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            raiz.aviso = "Contraseña incorrecta. Inténtalo de nuevo.";
            clave.text = "";
            clave.forceActiveFocus();
        }
    }

    Repeater {
        id: lista
        model: userModel
        delegate: Item { property string cuenta: model.name; property string visible_: model.realName || model.name }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: raiz.height * 0.755
        spacing: 14 * raiz.u

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !nombre.visible
            text: lista.count > 0 && lista.itemAt(raiz.usuario) ? lista.itemAt(raiz.usuario).visible_ : ""
            color: "white"
            font { family: "Instrument Sans"; pixelSize: 23 * raiz.u; weight: Font.DemiBold }
            MouseArea {
                anchors.fill: parent; anchors.margins: -10
                enabled: lista.count > 1
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: { raiz.usuario = (raiz.usuario + 1) % lista.count; clave.text = ""; clave.forceActiveFocus(); }
            }
        }
        Campo { id: nombre; visible: lista.count === 0; pista: "Usuario"; onAceptado: clave.forceActiveFocus() }
        Campo {
            id: clave
            secreto: true; pista: "Contraseña"; focus: true
            onAceptado: raiz.entrar()
            Rectangle {
                anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 6 * raiz.u }
                width: 44 * raiz.u; height: width; radius: 13 * raiz.u
                color: zona.pressed ? "#17565d" : "#1f6f78"
                Canvas {
                    anchors.centerIn: parent; width: 20; height: 20
                    onPaint: {
                        var c = getContext("2d"); c.strokeStyle = "white"; c.lineWidth = 2; c.lineCap = "round"; c.lineJoin = "round";
                        c.beginPath(); c.moveTo(4, 10); c.lineTo(16, 10); c.moveTo(11, 5); c.lineTo(16, 10); c.lineTo(11, 15); c.stroke();
                    }
                }
                MouseArea { id: zona; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: raiz.entrar() }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: raiz.aviso !== "" ? raiz.aviso : (keyboard.capsLock ? "Bloq Mayús está activado" : " ")
            color: "white"
            font { family: "Instrument Sans"; pixelSize: 15 * raiz.u; weight: Font.Medium }
        }
    }

    Row {
        anchors { left: parent.left; bottom: parent.bottom; margins: 34 * raiz.u }
        spacing: 10 * raiz.u
        Image { source: "logo.svg"; sourceSize.width: 30 * raiz.u; sourceSize.height: 30 * raiz.u; anchors.verticalCenter: parent.verticalCenter }
        Text { text: "Alba"; color: "white"; font { family: "Instrument Sans"; pixelSize: 19 * raiz.u; weight: Font.DemiBold } anchors.verticalCenter: parent.verticalCenter }
    }

    // Sesion, suspender, reiniciar y apagar
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 26 * raiz.u }
        spacing: 6 * raiz.u
        Accion { rotulo: sesiones.count > 0 && sesiones.itemAt(raiz.sesion) ? sesiones.itemAt(raiz.sesion).titulo : ""; visible: sesiones.count > 1; onPulsado: raiz.sesion = (raiz.sesion + 1) % sesiones.count }
        Accion { rotulo: "Suspender"; visible: sddm.canSuspend; onPulsado: sddm.suspend() }
        Accion { rotulo: "Reiniciar"; visible: sddm.canReboot; onPulsado: sddm.reboot() }
        Accion { rotulo: "Apagar"; visible: sddm.canPowerOff; onPulsado: sddm.powerOff() }
    }
    Repeater { id: sesiones; model: sessionModel; delegate: Item { property string titulo: model.name } }

    Component.onCompleted: (nombre.visible ? nombre : clave).forceActiveFocus()
}
