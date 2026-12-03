import QtQuick

// Barra inferior (versão web): auto, aposta e start.
Item {
    id: bottomBar
    height: 50

    property bool autoActive
    property bool startActive
    property bool spinning: false // ligado a slotMachine.spinning no Main

    signal autoClicked()
    signal startClicked()
    signal decrementClicked()
    signal incrementClicked()
    signal maxValueClicked()

    Image { // fundo da barra
        anchors.fill: parent
        source: "../assets/BGbottonbar.png"
    }

    Image { // Botão auto
        id: autobutton
        width: 61
        height: 31
        source: bottomBar.autoActive ? "../assets/PressedAutoButton.png" : "../assets/NormalAutoButton.png"
        anchors.bottom: bottomBar.bottom
        anchors.left: bottomBar.left
        anchors.bottomMargin: 4
        anchors.leftMargin: 8
        MouseArea {
            anchors.fill: parent
            onClicked: autoClicked()
        }
    }

    Image { // Começo (girar)
        id: startbutton
        anchors.bottom: bottomBar.bottom
        anchors.right: parent.right
        anchors.bottomMargin: 4
        anchors.rightMargin: 8
        width: 61
        height: 31
        source: bottomBar.startActive ? "../assets/PrecessedStartButton.png" : "../assets/NormalStartButton.png"
        opacity: bottomBar.spinning ? 0.5 : 1.0
        MouseArea {
            anchors.fill: parent
            enabled: !bottomBar.spinning // só clica quando não está girando
            onClicked: {
                functionSounds.playClickSoundEffect()
                startClicked()
            }
        }
    }

    Row {
        id: centerLineItens
        height: 25
        width: 200
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 8

        Image { // Texto bet
            id: betText
            width: 35
            height: 19
            source: "../assets/BetText.png"
            anchors.verticalCenter: parent.verticalCenter
        }

        Text { // Valor atual a ser apostado
            id: currentBetText
            width: 35
            text: scene.betStack
            color: "#DDDDDD"
            horizontalAlignment: Text.AlignHCenter
            anchors.verticalCenter: parent.verticalCenter
        }

        Image { // Sinal de menos
            id: minus
            width: 27
            height: 23
            source: "../assets/ButtonMinus.png"
            anchors.verticalCenter: parent.verticalCenter
            MouseArea {
                anchors.fill: parent
                onClicked: decrementClicked()
            }
        }

        Image { // Sinal de mais
            id: plus
            width: 30
            height: 23
            source: "../assets/ButtonPlus.png"
            anchors.verticalCenter: parent.verticalCenter
            MouseArea {
                anchors.fill: parent
                onClicked: incrementClicked()
            }
        }

        Image { // Botão máximo
            id: max
            width: 50
            height: 23
            source: "../assets/MaxText.png"
            anchors.verticalCenter: parent.verticalCenter
            MouseArea {
                anchors.fill: parent
                onClicked: maxValueClicked()
            }
        }
    }
}
