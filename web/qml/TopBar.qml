import QtQuick

// Barra de topo (versão web). Logo, saldo e botão de Regras.
Item {
    id: item
    height: 51

    signal rulesClicked()
    signal soundToggled(bool on)
    property bool soundOn: true

    Image { // imagem de fundo
        source: "../assets/BGtopbar.png"
        anchors.fill: parent
        fillMode: Image.Stretch
    }

    Image { // logo
        width: 241
        height: 46
        source: "../assets/GameLogo.png"
        fillMode: Image.PreserveAspectFit
        anchors.top: parent.top
        anchors.topMargin: 2
        anchors.horizontalCenter: parent.horizontalCenter
    }

    // --- Botão de Regras (lado esquerdo) ---
    Rectangle {
        id: rulesBtn
        width: 74
        height: 30
        radius: 8
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        color: rulesHover.hovered ? "#f5c451" : "#c98f2e"
        border.color: "#2a1a10"
        border.width: 1
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: "REGRAS"
            color: "#2a1a10"
            font.pixelSize: 13
            font.bold: true
        }
        HoverHandler { id: rulesHover }
        TapHandler { onTapped: item.rulesClicked() }
    }

    // --- Botão de som (toggle) ao lado das regras ---
    Rectangle {
        id: soundBtn
        width: 30
        height: 30
        radius: 8
        anchors.left: rulesBtn.right
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        color: sndHover.hovered ? "#f5c451" : "#c98f2e"
        border.color: "#2a1a10"
        border.width: 1
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: item.soundOn ? "\u266A" : "\u2715" // nota musical / x
            color: "#2a1a10"
            font.pixelSize: 16
            font.bold: true
        }
        HoverHandler { id: sndHover }
        TapHandler {
            onTapped: {
                item.soundOn = !item.soundOn
                item.soundToggled(item.soundOn)
            }
        }
    }

    // --- Saldo (lado direito) ---
    Image {
        id: moneyImg
        width: 28
        height: 24
        source: "../assets/GameCoin.png"
        fillMode: Image.PreserveAspectFit
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
    }

    Text {
        text: scene.creditStack
        color: "#ffe9a8"
        font.pixelSize: 16
        font.bold: true
        style: Text.Outline
        styleColor: "#5a3a1c"
        anchors.verticalCenter: moneyImg.verticalCenter
        anchors.right: moneyImg.left
        anchors.rightMargin: 6
    }
}
