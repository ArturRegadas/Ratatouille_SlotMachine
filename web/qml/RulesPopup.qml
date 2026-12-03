import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Popup de Regras do jogo. Estilizado, com tema Ratatouille.
Popup {
    id: rules
    modal: true
    focus: true
    dim: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    // Centraliza no overlay e ocupa boa parte da tela lógica.
    anchors.centerIn: Overlay.overlay
    width: 560
    height: 440

    background: Rectangle {
        radius: 16
        color: "#2a1a10"
        border.color: "#e0a73c"
        border.width: 3
        // leve gradiente quente (cozinha)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#3a2416" }
            GradientStop { position: 1.0; color: "#1c110a" }
        }
    }

    contentItem: ColumnLayout {
        spacing: 12
        anchors.margins: 18

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: "REGRAS DO JOGO"
            color: "#f5c451"
            font.pixelSize: 28
            font.bold: true
            font.family: "Georgia"
        }

        Rectangle { Layout.fillWidth: true; height: 2; color: "#e0a73c"; opacity: 0.6 }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: rulesText.height
            clip: true
            ScrollBar.vertical: ScrollBar {}

            Text {
                id: rulesText
                width: parent.width - 12
                wrapMode: Text.WordWrap
                color: "#f0e4d0"
                font.pixelSize: 15
                lineHeight: 1.15
                textFormat: Text.RichText
                text: "<b>Objetivo:</b> gire os 5 reels e forme combinações nas linhas de pagamento para ganhar créditos.<br><br>" +
                      "<b>Apostar:</b> use <b>+</b> e <b>−</b> para ajustar a aposta, ou <b>MAX</b> para apostar o máximo. A aposta é descontada ao girar.<br><br>" +
                      "<b>Ganhar:</b> o prêmio é creditado na sua carteira <b>imediatamente</b> ao fim do giro. O valor depende do símbolo, de quantos aparecem em sequência e dos multiplicadores das cartas especiais.<br><br>" +
                      "<b>Linhas:</b> há 9 linhas de pagamento (retas e em zigue-zague). As linhas vencedoras são destacadas após cada giro.<br><br>" +
                      "<b>Cartas especiais</b> (Horst, Larousse, Seasoning, Donut, Wooden Spoon) multiplicam o prêmio. <b>Poison</b> anula a linha.<br><br>" +
                      "<b>Giros grátis:</b> sequências longas de um mesmo símbolo concedem rodadas adicionais, sem custo de aposta.<br><br>" +
                      "<b>Mini-jogo \"Cozinha do Rémy\":</b> quando a carta especial <b>Wooden Spoon</b> aparece na grade, você ganha o direito de escolher um prato coberto e revelar um multiplicador que é aplicado ao seu saldo!<br><br>" +
                      "<b>Auto:</b> gira automaticamente até você desligar ou o saldo acabar."
            }
        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "FECHAR"
            onClicked: rules.close()
            contentItem: Text {
                text: parent.text
                color: "#2a1a10"
                font.bold: true
                font.pixelSize: 16
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                implicitWidth: 140
                implicitHeight: 38
                radius: 10
                color: parent.down ? "#c98f2e" : "#f5c451"
            }
        }
    }
}
