import QtQuick
import "../config"

// Versão web: usa o SlotMachine reimplementado em Qt Quick puro.
SlotMachine {
    id: machine
    rowCount: 3 // quantidade de linhas visíveis
    reelCount: 5 // quantidade de reels (colunas)
    model: SymbolRats // modelo do caça-níquel
    delegate: Symbol { // forma genérica de colocar as imagens dos itens
        // Dimensões de cada célula (o Repeater/Column usa o tamanho do item).
        width: machine.defaultReelWidth
        height: machine.defaultItemHeight
        imageSouce: Qt.resolvedUrl("../../assets/slotMachine/") + modelData.data.source
        symbolIsSpecial: modelData.data.special === true
        symbolIsPoison: (modelData.data.category && modelData.data.category.length > 0)
                        ? modelData.data.category[0] === "Poison" : false
    }
}
