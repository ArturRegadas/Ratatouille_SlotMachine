pragma Singleton
import QtQuick
import "SymbolData.js" as Data

// Singleton QML que delega para a biblioteca JS SymbolData.js.
// Mantém a API pública usada pelo jogo: symbols, getSymbolData, getWinFactor,
// isSpecial, getCategory.
QtObject {
    readonly property var symbols: Data.getSymbols()

    function getSymbolData(symbol) {
        return Data.getSymbolData(symbol)
    }

    function getWinFactor(sy, len) {
        return Data.getWinFactor(sy, len)
    }

    function isSpecial(sy) {
        return Data.isSpecial(sy)
    }

    function getCategory(sy) {
        return Data.getCategory(sy)
    }
}
