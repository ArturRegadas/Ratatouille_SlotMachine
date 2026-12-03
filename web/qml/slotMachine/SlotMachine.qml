import QtQuick
import "../config/SymbolData.js" as Data

/*
  Reimplementação em Qt Quick puro do componente SlotMachine do Felgo.

  Mantém o mesmo contrato público que o restante do jogo usa, para que a lógica
  de vitória (WinAnalysis / WinningLine) continue funcionando sem alterações:

    Propriedades:
      rowCount          - linhas visíveis por reel (3)
      reelCount         - número de reels/colunas (5)
      model             - objeto com .symbols (SymbolRats)
      delegate          - Component para renderizar cada célula (recebe `modelData`)
      defaultItemHeight - altura de cada célula
      defaultReelWidth  - largura de cada reel/coluna
      spinVelocity      - velocidade do giro (informativo/compatibilidade)
      reelStopDelay     - atraso extra entre a parada de cada reel (ms)
      spinning          - true enquanto gira

    Métodos:
      spin(duration)    - inicia o giro; `duration` é o tempo base em ms
      getItemData(reel,row) - retorna { type, data } da célula visível

    Sinais:
      spinStarted()
      spinEnded()
*/
Item {
    id: machine

    property int rowCount: 3
    property int reelCount: 5
    property var model
    property Component delegate

    property int defaultItemHeight: 80
    property int defaultReelWidth: 67
    property int spinVelocity: 350
    property int reelStopDelay: 400

    property bool spinning: false

    signal spinStarted()
    signal spinEnded()
    signal reelStopped(int reelIndex) // emitido quando cada reel para (para sincronizar som)

    width: reelCount * defaultReelWidth
    // altura controlada externamente (defaultItemHeight é derivado dela no Main)

    // Lista de nomes de símbolos expandida pela frequência (tira "física" do reel).
    // Símbolos com maior frequency aparecem mais vezes -> menor chance de prêmio.
    property var _symbolPool: []

    function _buildPool() {
        var pool = []
        var syms = Data.getSymbols()
        if (!syms)
            return pool
        var keys = Object.keys(syms)
        for (var i = 0; i < keys.length; ++i) {
            var name = keys[i]
            var freq = syms[name].frequency
            if (freq === undefined || freq < 1)
                freq = 1
            for (var f = 0; f < freq; ++f)
                pool.push(name)
        }
        return pool
    }

    function _randomSymbol() {
        if (_symbolPool.length === 0)
            _symbolPool = _buildPool()
        var idx = Math.floor(Math.random() * _symbolPool.length)
        return _symbolPool[idx]
    }

    // Estado lógico: matriz [reel][row] com o nome do símbolo visível em cada célula.
    property var _grid: []

    function _initGrid() {
        var g = []
        for (var r = 0; r < reelCount; ++r) {
            var col = []
            for (var row = 0; row < rowCount; ++row)
                col.push(_randomSymbol())
            g.push(col)
        }
        _grid = g
    }

    // API consumida por WinAnalysis/WinningLine.
    function getItemData(reel, row) {
        var type = (_grid[reel] && _grid[reel][row] !== undefined) ? _grid[reel][row] : "Skiner"
        var data = Data.getSymbolData(type)
        return { "type": type, "data": data }
    }

    Component.onCompleted: {
        _symbolPool = _buildPool()
        _initGrid()
    }

    // Representação visual: um Row de reels, cada um uma coluna animada.
    Row {
        id: reelsRow
        anchors.fill: parent

        Repeater {
            id: reelsRepeater
            model: machine.reelCount

            // Cada reel é um Reel.qml (coluna rolável)
            Reel {
                id: reelItem
                reelIndex: index
                width: machine.defaultReelWidth
                height: machine.height
                itemHeight: machine.defaultItemHeight
                rowCount: machine.rowCount
                cellDelegate: machine.delegate
                symbolProvider: machine
            }
        }
    }

    // Controle do giro
    property int _reelsStopped: 0

    function spin(extraSpins) {
        if (spinning)
            return
        spinning = true
        _reelsStopped = 0
        spinStarted()

        // Sorteia o resultado final de cada reel e dispara a animação com delay escalonado.
        for (var r = 0; r < machine.reelCount; ++r) {
            var finalSymbols = []
            for (var row = 0; row < machine.rowCount; ++row)
                finalSymbols.push(_randomSymbol())
            // guarda no grid lógico já (a animação apenas revela)
            _grid[r] = finalSymbols

            var reel = reelsRepeater.itemAt(r)
            if (reel) {
                var baseDuration = Math.max(400, spinVelocity + r * reelStopDelay)
                reel.startSpin(finalSymbols, baseDuration)
            }
        }
        // força reavaliação de _grid (atribuição de elemento não dispara binding)
        _grid = _grid.slice()
    }

    // Chamado por cada Reel quando sua animação de parada termina.
    function _onReelStopped() {
        reelStopped(_reelsStopped)
        _reelsStopped += 1
        if (_reelsStopped >= machine.reelCount) {
            spinning = false
            spinEnded()
        }
    }
}
