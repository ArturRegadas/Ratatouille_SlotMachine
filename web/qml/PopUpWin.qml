import QtQuick
import QtQuick.Controls

// Popup de big win (versão web). A música do big win só para ao fechar o popup.
Popup {
    property int flyMoney: 0
    id: customPopup
    modal: true
    focus: true
    width: 0
    height: 0
    opacity: 0.0 // inicia invisível para aplicar o fade-in
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    anchors.centerIn: parent

    AnimatedImage {
        id: exploImage
        source: "../assets/explosion.gif"
        width: 1200
        height: 700
        anchors.centerIn: parent
        playing: true
    }

    Image {
        id: jackpotImage
        source: "../assets/JackPot.png"
        width: 700
        height: 400
        anchors.centerIn: parent
        MouseArea {
            anchors.fill: parent
            onClicked: closePopup()
        }
    }

    Text {
        id: popUpMoney
        text: customPopup.flyMoney
        width: 100
        color: "#DDDDDD"
        horizontalAlignment: Text.AlignHCenter
        anchors.top: parent.top
        anchors.topMargin: 23
        anchors.horizontalCenter: parent.horizontalCenter
        font.pixelSize: 80
    }

    SequentialAnimation {
        id: fadeInAnimation
        PropertyAnimation { target: customPopup; property: "opacity"; from: 0.0; to: 1.0; duration: 500 }
    }

    SequentialAnimation {
        id: fadeOutAnimation
        PropertyAnimation { target: customPopup; property: "opacity"; from: 1.0; to: 0.0; duration: 500 }
    }

    AnimatedImage {
        id: ballonImage
        source: "../assets/ballon.gif"
        width: 1200
        height: 700
        anchors.centerIn: parent
        playing: true
    }

    function openPopup() {
        customPopup.visible = true
        fadeInAnimation.start()
    }

    Timer {
        id: endPopUpTimer
        interval: 600
        repeat: false
        running: false

        onTriggered: {
            customPopup.visible = false
            functionSounds.stopJackPot()
        }
    }

    function closePopup() {
        endPopUpTimer.start()
        fadeOutAnimation.start()
    }
}
