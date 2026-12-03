import QtQuick
import QtQuick.Controls

/*
  Mini-jogo "Cozinha do Rémy".

  Acionado quando a carta especial Wooden Spoon aparece na grade (ver Main.qml).
  O jogador escolhe um de três pratos cobertos; cada prato esconde um
  multiplicador. O multiplicador sorteado é aplicado ao saldo via o sinal
  `finished(multiplier)`.
*/
Item {
    id: miniGame
    anchors.fill: parent
    visible: false

    // Emite o multiplicador escolhido (ex.: 2, 3, 5).
    signal finished(int multiplier)

    property var _values: [2, 3, 5]
    property bool _picked: false

    function open() {
        _picked = false
        // embaralha os multiplicadores sob os pratos
        var v = [2, 3, 5]
        for (var i = v.length - 1; i > 0; --i) {
            var j = Math.floor(Math.random() * (i + 1))
            var t = v[i]; v[i] = v[j]; v[j] = t
        }
        _values = v
        plate0.reveal = false
        plate1.reveal = false
        plate2.reveal = false
        visible = true
        appear.start()
    }

    // Fundo escurecido
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.78
    }

    MouseArea { anchors.fill: parent } // bloqueia cliques atrás

    Column {
        id: panel
        anchors.centerIn: parent
        spacing: 18
        opacity: 0
        scale: 0.85

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "COZINHA DO RÉMY"
            color: "#f5c451"
            font.pixelSize: 34
            font.bold: true
            font.family: "Georgia"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: miniGame._picked ? "Multiplicador aplicado!" : "Escolha um prato e descubra seu multiplicador"
            color: "#f0e4d0"
            font.pixelSize: 16
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 24

            Plate { id: plate0; index: 0 }
            Plate { id: plate1; index: 1 }
            Plate { id: plate2; index: 2 }
        }
    }

    ParallelAnimation {
        id: appear
        NumberAnimation { target: panel; property: "opacity"; from: 0; to: 1; duration: 350 }
        NumberAnimation { target: panel; property: "scale"; from: 0.85; to: 1; duration: 350; easing.type: Easing.OutBack }
    }

    Timer {
        id: closeTimer
        interval: 1400
        onTriggered: {
            miniGame.visible = false
            miniGame.finished(miniGame._values[miniGame._pickedIndex])
        }
    }
    property int _pickedIndex: 0

    function _pick(idx) {
        if (_picked)
            return
        _picked = true
        _pickedIndex = idx
        if (idx === 0) plate0.reveal = true
        else if (idx === 1) plate1.reveal = true
        else plate2.reveal = true
        closeTimer.start()
    }

    // Componente de prato reutilizável
    component Plate: Item {
        id: plate
        property int index: 0
        property bool reveal: false
        width: 120
        height: 120

        Rectangle {
            anchors.fill: parent
            radius: 14
            color: plate.reveal ? "#f5c451" : (hover.hovered ? "#8a5a2a" : "#5a3a1c")
            border.color: "#e0a73c"
            border.width: 3
            Behavior on color { ColorAnimation { duration: 150 } }

            Text {
                anchors.centerIn: parent
                text: plate.reveal ? ("x" + miniGame._values[plate.index]) : "?"
                color: plate.reveal ? "#2a1a10" : "#f0e4d0"
                font.pixelSize: plate.reveal ? 40 : 48
                font.bold: true
            }
        }
        HoverHandler { id: hover }
        TapHandler {
            onTapped: miniGame._pick(plate.index)
        }
    }
}
