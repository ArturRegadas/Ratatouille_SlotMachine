import QtQuick
import QtQuick.Window
import QtQuick.Controls
import "slotMachine"

/*
  Versão web (Qt Quick puro) do jogo.

  Substitui o GameWindow/Scene do Felgo por:
    - Window (janela da aplicação / canvas do navegador)
    - um Item "content" com tamanho lógico fixo (920x640), escalado para caber
      na janela mantendo o aspect ratio (equivalente ao scaling do Felgo).
    - `scene` é um Item com as mesmas propriedades usadas pelo jogo. A propriedade
      `gameWindowAnchorItem` aponta para o próprio content, mantendo o contrato
      que TopBar/BottonBar/BoxWinning esperam.
*/
Window {
    id: appWindow
    visible: true
    width: 920
    height: 640
    title: "Ratatouille Slot Machine"
    color: "#1859c9"

    // Tamanho lógico de referência (o mesmo do GameWindow original)
    readonly property int logicalWidth: 920
    readonly property int logicalHeight: 640

    // Container escalado: mantém proporção e centraliza, como o GameWindow do Felgo.
    Item {
        id: viewport
        anchors.fill: parent

        Item {
            id: content
            width: appWindow.logicalWidth
            height: appWindow.logicalHeight
            anchors.centerIn: parent
            scale: Math.min(viewport.width / width, viewport.height / height)

            // Fundo que preenche além do content, caso a janela tenha outra proporção
            // (desenhado no nível do viewport via appWindow.color).

            Sounds {
                id: functionSounds
            }

            Chronometer {
                id: restTimer
            }

            PopUpWin {
                id: myPopup
                parent: content
            }

            RulesPopup {
                id: rulesPopup
            }

            MouseArea {
                anchors.fill: parent
                onClicked: functionSounds.playBackground() // libera o áudio na 1ª interação
            }

            // "scene" equivalente: um Item que ocupa todo o content.
            Item {
                id: scene
                anchors.fill: parent

                // gameWindowAnchorItem apontava para a área útil da janela no Felgo.
                // Aponta para o próprio scene (que preenche o content), para que
                // TopBar/BottonBar/etc. ancorem em um pai/irmão válido.
                property Item gameWindowAnchorItem: scene

                // Bet
                property int betStack: 100
                property int previous_betStack: 5
                //
                property int creditStack: 10000
                property int previous_creditStack: 0
                property int additionalSpin: 0
                property int sumCreditStack: 0
                property int minbet: 100
                //
                property int visibelIndex: 0
                //
                property var combinationsColors: []
                property var combinationsNames: []
                property var combinationsInt: []

                // O saldo é atualizado direto, sem animação de contagem.
                Timer {
                    id: sleep
                    interval: 700
                    onTriggered: {
                        if (scene.visibelIndex > winCheck.currentLines.length - 1) {
                            sleep.stop()
                            scene.visibelIndex = 0
                            winCheck.hideLines()
                            if (scene.additionalSpin) scene.startSlotMachine()
                        } else {
                            winCheck.hideLines()
                            winCheck.currentLines[scene.visibelIndex].visible = true
                            ++scene.visibelIndex
                            sleep.restart()
                        }
                    }
                }
                //
                // Fundo base: gradiente quente (preenche qualquer área sobrando).
                Rectangle {
                    anchors.fill: scene.gameWindowAnchorItem
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#3a2416" }
                        GradientStop { position: 0.5; color: "#241610" }
                        GradientStop { position: 1.0; color: "#15100b" }
                    }
                }

                // Fundo principal em alta resolução (1000x674), cobrindo a tela.
                Image {
                    anchors.fill: scene.gameWindowAnchorItem
                    source: "../assets/backgroundMain.png"
                    fillMode: Image.PreserveAspectCrop
                    smooth: true
                    mipmap: true
                    opacity: 0.9
                }

                // Vinheta escura nas bordas para dar foco ao centro.
                Rectangle {
                    anchors.fill: scene.gameWindowAnchorItem
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#99000000" }
                        GradientStop { position: 0.25; color: "#00000000" }
                        GradientStop { position: 0.75; color: "#00000000" }
                        GradientStop { position: 1.0; color: "#99000000" }
                    }
                }

                // Moldura dourada ao redor dos reels (atrás da roleta).
                Rectangle {
                    anchors.centerIn: slotMachine
                    width: slotMachine.width + 20
                    height: slotMachine.height + 20
                    radius: 16
                    color: "#ee1c120b"
                    border.color: "#e0a73c"
                    border.width: 4
                    // leve brilho interno
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 4
                        radius: 12
                        color: "transparent"
                        border.color: "#8a5a2a"
                        border.width: 2
                    }
                }

                Ratatouille { //Roleta
                    property bool firtColumnRun: true

                    id: slotMachine
                    anchors.verticalCenter: scene.verticalCenter
                    anchors.horizontalCenter: scene.horizontalCenter
                    //
                    height: scene.gameWindowAnchorItem.height - topBar.height - bottomBar.height - 28
                    defaultItemHeight: Math.round(slotMachine.height / slotMachine.rowCount)
                    defaultReelWidth: Math.round(defaultItemHeight / 80 * 67)
                    width: defaultReelWidth * reelCount
                    spinVelocity: scene.additionalSpin ? 450 : 600
                    //
                    onSpinEnded: scene.endedSlotMachine()

                    onSpinStarted: {
                        // Intervalo entre a parada de cada reel.
                        slotMachine.reelStopDelay = 300
                    }

                    // Som de parada sincronizado: toca exatamente quando cada reel para.
                    onReelStopped: (reelIndex) => functionSounds.playStopLine()
                }

                WinAnalysis {
                    id: winCheck
                    anchors.verticalCenter: slotMachine.verticalCenter
                    anchors.horizontalCenter: slotMachine.horizontalCenter
                    height: slotMachine.height
                    width: Math.round(height / 240 * 408)
                }

                TopBar { // Aba acima da roleta
                    id: topBar
                    width: scene.gameWindowAnchorItem.width
                    anchors.top: scene.gameWindowAnchorItem.top
                    anchors.horizontalCenter: scene.gameWindowAnchorItem.horizontalCenter
                    onRulesClicked: rulesPopup.open()
                    onSoundToggled: (on) => functionSounds.setMuted(!on)
                }

                BottonBar { // Aba abaixo da roleta
                    id: bottomBar
                    width: scene.gameWindowAnchorItem.width
                    anchors.bottom: scene.gameWindowAnchorItem.bottom
                    anchors.horizontalCenter: scene.gameWindowAnchorItem.horizontalCenter
                    spinning: slotMachine.spinning
                    onAutoClicked: scene.autoStartSlotMachine()
                    onStartClicked: scene.startSlotMachine()
                    onDecrementClicked: scene.decrementBetInSlotMachine()
                    onIncrementClicked: scene.incrementBetInSlotMachine()
                    onMaxValueClicked: scene.maxBetInSlotMachine()
                }

                BoxWinning {
                    id: boxWinning
                    anchors.centerIn: parent
                    width: scene.gameWindowAnchorItem.width
                    height: scene.gameWindowAnchorItem.height
                    visible: false
                }
                // Funções

                // Gira a caça-níquel
                // Economia simplificada: a aposta é debitada no início do giro e
                // o prêmio é creditado imediatamente ao terminar (endedSlotMachine).
                function startSlotMachine() {
                    functionSounds.playBackground()
                    if (slotMachine.spinning)
                        return
                    // Em giros grátis (additionalSpin) não cobra aposta.
                    if (!scene.additionalSpin) {
                        if (scene.betStack > scene.creditStack)
                            return // sem saldo suficiente
                        scene.previous_betStack = scene.betStack
                        scene.creditStack -= scene.betStack // debita a aposta na hora
                    }
                    // Zera o ganho a ser contabilizado nesta rodada.
                    scene.previous_creditStack = 0
                    functionSounds.stopJackPot() // um novo giro encerra o big win anterior
                    bottomBar.startActive = !bottomBar.autoActive
                    winCheck.reset()
                    functionSounds.playStartMusicBG() // música do giro
                    slotMachine.spin(utils.generateRandomValueBetween(300, 750))
                }

                //Função chamada após o termino da rodada
                function endedSlotMachine() {
                    // winCheck.validate acumula o ganho desta rodada em previous_creditStack.
                    var won = winCheck.validate(slotMachine, scene.previous_betStack)

                    if (won) {
                        // Credita o prêmio IMEDIATAMENTE.
                        scene.creditStack += won

                        if (scene.additionalSpin > 1) {
                            winCheck.currentLines[0].visible = true
                            scene.visibelIndex = 1
                            if (!combinationsNames.length) sleep.start()
                        }
                        if (!combinationsNames.length) winCheck.displayWinningLines()
                        bottomBar.autoActive = false
                        bottomBar.startActive = false
                        functionSounds.playSimpleWin()
                        if (won >= scene.betStack * 5) {
                            functionSounds.playJackPot()
                            myPopup.flyMoney = won
                            myPopup.openPopup()
                        }
                    }

                    if (scene.combinationsNames.length) {
                        boxWinning.visible = true
                        for (var i = 0; i < combinationsNames.length; ++i) {
                            boxWinning.createBlocks(combinationsNames[i], combinationsColors[i], combinationsInt[i])
                        }
                    }
                    if (scene.additionalSpin) {
                        --scene.additionalSpin
                        bottomBar.autoActive = false
                    }
                    bottomBar.startActive = false

                    // Mini-jogo "Cozinha do Rémy": RARO. Só dispara se a carta Wooden
                    // Spoon apareceu E numa chance pequena (20%), para não ser frequente.
                    if (scene.hasSymbolOnGrid("WoodenSpoon") && Math.random() < 0.20) {
                        bottomBar.autoActive = false
                        miniGame.open()
                        return // o auto/fast é retomado quando o mini-jogo fecha
                    }

                    autoStartTimer.start()
                }

                // Verifica se um símbolo está visível na grade atual dos reels.
                function hasSymbolOnGrid(symbolName) {
                    for (var r = 0; r < slotMachine.reelCount; ++r) {
                        for (var row = 0; row < slotMachine.rowCount; ++row) {
                            if (slotMachine.getItemData(r, row).type === symbolName)
                                return true
                        }
                    }
                    return false
                }
                Timer {
                    id: autoStartTimer
                    interval: 1000
                    repeat: false
                    running: false

                    onTriggered: {
                        if ((((bottomBar.autoActive && scene.previous_betStack <= scene.creditStack) | scene.additionalSpin) && !scene.combinationsNames.length)) {
                            scene.startSlotMachine()
                        } else {
                            autoStartTimer.stop()
                            scene.combinationsNames = []
                            scene.combinationsInt = []
                            scene.combinationsColors = []
                        }
                    }
                }

                //Gira automaticamente a caça níquel
                function autoStartSlotMachine() {
                    bottomBar.autoActive = !bottomBar.autoActive
                    startSlotMachine()
                    autoStartTimer.start()
                }
                //

                // Aumenta o valor apostado
                function incrementBetInSlotMachine() {
                    functionSounds.playClickSoundEffect()
                    if (betStack + scene.minbet <= creditStack)
                        betStack += scene.minbet
                }

                // Diminui o valor a ser apostado
                function decrementBetInSlotMachine() {
                    functionSounds.playClickSoundEffect()
                    if (betStack - scene.minbet >= scene.minbet)
                        betStack -= scene.minbet
                }

                // Define o valor apostado para a quantia da carteira
                function maxBetInSlotMachine() {
                    functionSounds.playClickSoundEffect()

                    var current_value = creditStack
                    for (var i = current_value; i > current_value - scene.minbet - 1; i--) {
                        if (i % scene.minbet === 0)
                            betStack = i
                        break
                    }
                }
            }

            // Mini-jogo "Cozinha do Rémy" (por cima de tudo, dentro do content).
            MiniGame {
                id: miniGame
                z: 1000
                onFinished: (multiplier) => {
                    var bonus = scene.previous_betStack * multiplier
                    scene.creditStack += bonus
                    functionSounds.playSimpleWin()
                    // retoma o giro automático, se estiver ligado
                    scene.combinationsNames = []
                    scene.combinationsInt = []
                    scene.combinationsColors = []
                }
            }
        }
    }

    // Helper global equivalente ao `utils` do Felgo (apenas o método usado).
    QtObject {
        id: utils
        function generateRandomValueBetween(min, max) {
            if (max < min) {
                var t = min; min = max; max = t
            }
            return Math.floor(Math.random() * (max - min + 1)) + min
        }
    }
}
