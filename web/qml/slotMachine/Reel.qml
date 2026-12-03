import QtQuick
import "../config/SymbolData.js" as Data

/*
  Uma coluna (reel) da slot machine, em Qt Quick puro.

  Mostra `rowCount` células visíveis. Ao girar, uma tira de símbolos aleatórios
  rola de cima para baixo e desacelera até parar exibindo os `finalSymbols`.

  O delegate externo (Symbol) espera `modelData.data.source/.special/.category`.
  Por isso o stripModel é uma lista de objetos COMPLETOS { type, data }, e esse
  objeto é entregue diretamente como `modelData` do Repeater.
*/
Item {
    id: reel
    clip: true

    property int reelIndex: 0
    property int rowCount: 3
    property int itemHeight: 80
    property Component cellDelegate
    property var symbolProvider   // SlotMachine: fornece _randomSymbol() e model

    // Símbolos de "enchimento" acima das células finais (sensação de rolagem).
    property int fillerCount: 18

    // Lista de objetos { type, data } — `data` já resolvido do modelo.
    property var stripModel: []

    function _randomName() {
        return symbolProvider ? symbolProvider._randomSymbol() : "Skiner"
    }

    // Monta um objeto completo pronto para o delegate (modelData.data.*).
    function _entryFor(name) {
        var d = Data.getSymbolData(name)
        if (!d)
            d = { "source": "", "special": false, "category": [] }
        return { "type": name, "data": d }
    }

    function _rebuildIdleStrip() {
        var arr = []
        for (var i = 0; i < rowCount; ++i)
            arr.push(_entryFor(_randomName()))
        stripModel = arr
        strip.y = 0
    }

    Component.onCompleted: _rebuildIdleStrip()

    // Container que desliza verticalmente
    Column {
        id: strip
        width: reel.width
        y: 0

        Repeater {
            id: stripRepeater
            model: reel.stripModel
            // O delegate (Symbol) recebe `modelData` = objeto { type, data }
            delegate: reel.cellDelegate
        }
    }

    // Garante que cada célula tenha o tamanho correto, mesmo que o delegate
    // externo (Symbol, um Item sem tamanho próprio) não defina width/height.
    // Fazemos isso envolvendo via onItemAdded não é trivial; em vez disso o
    // SlotMachine define o delegate com width/height herdados — ver Ratatouille.qml.

    NumberAnimation {
        id: spinAnim
        target: strip
        property: "y"
        easing.type: Easing.OutCubic
        onStopped: reel._finishSpin()
    }

    property var _finalSymbols: []

    function startSpin(finalSymbols, duration) {
        _finalSymbols = finalSymbols

        // Monta a tira: [fillers aleatórios] + [símbolos finais]
        var arr = []
        for (var i = 0; i < fillerCount; ++i)
            arr.push(_entryFor(_randomName()))
        for (var j = 0; j < rowCount; ++j)
            arr.push(_entryFor(finalSymbols[j]))
        stripModel = arr

        var startY = 0
        var endY = -(fillerCount * reel.itemHeight)
        strip.y = startY

        spinAnim.stop()
        spinAnim.from = startY
        spinAnim.to = endY
        spinAnim.duration = duration
        spinAnim.start()
    }

    function _finishSpin() {
        // Após parar, reduz a tira apenas aos símbolos finais (reset limpo)
        var arr = []
        for (var i = 0; i < rowCount; ++i)
            arr.push(_entryFor(_finalSymbols[i]))
        stripModel = arr
        strip.y = 0

        if (reel.symbolProvider)
            reel.symbolProvider._onReelStopped()
    }
}
