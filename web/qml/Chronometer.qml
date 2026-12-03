import QtQuick

// Versão web (Qt Quick puro).
Item {

    property int playCount: 0
    property int intervalval: 1000
    property int qtdRepeat: 1
    Timer {
        id: firstTimer
        interval: 1000
        repeat: false
        running: false

        onTriggered: {
            functionSounds.playStopLine()
            audioTimer.start()
        }
    }

    Timer {
        id: audioTimer
        interval: intervalval
        repeat: true
        running: false

        onTriggered: {
            if (playCount < qtdRepeat) {
                functionSounds.playStopLine()
                playCount++
            } else {
                audioTimer.stop()
            }
        }
    }

    function playAudTimer() {
        firstTimer.start()
    }
}
