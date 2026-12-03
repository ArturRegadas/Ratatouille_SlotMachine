import QtQuick

/*
  Áudio do jogo. Toda a reprodução passa pela ponte C++ "AudioBridge"
  (audiobridge.cpp).

  Músicas (faixas em canais):
    - "bg":   música de fundo, em loop, começa no primeiro clique.
    - "spin": música que toca durante o giro e para quando o resultado é calculado.
  Big win: jackpotMusic.wav, tocado ao ganhar um prêmio grande (playJackPot).

  Efeitos curtos: clique, parada de reel, vitória simples.

  Os arquivos ficam ao lado do executável/página (copiados pelo CMake).
*/
Item {
    id: root

    readonly property string sfxDir: "assets/Sounds/"
    readonly property string bgMusic: "assets/music/MainMenuBG.ogg"
    readonly property string spinMusic: "assets/music/startGameMusic.ogg"

    property bool _bgRequested: false

    // Música de fundo em loop. Pode ser pedida antes do primeiro clique: a ponte
    // inicia assim que o navegador liberar o áudio.
    function playBackground() {
        if (_bgRequested)
            return
        _bgRequested = true
        AudioBridge.playTrack("bg", bgMusic, 0.45, true)
    }

    // Música do giro: começa quando o giro começa e para em stopMoneyEffect().
    function playStartMusicBG() {
        AudioBridge.playTrack("spin", spinMusic, 0.5, true)
    }

    // Chamado quando o resultado do giro é calculado (fim do giro).
    function stopMoneyEffect() {
        AudioBridge.stopTrack("spin")
    }

    // Efeitos pontuais
    function playClickSoundEffect() { AudioBridge.playSfx(sfxDir + "ClickSoundEffect.wav", 0.7) }
    function playStartCoin()        { AudioBridge.playSfx(sfxDir + "startCoin.wav", 0.7) }
    function playStopLine()         { AudioBridge.playSfx(sfxDir + "stopLine.wav", 0.6) }
    function playSimpleWin()        { AudioBridge.playSfx(sfxDir + "cashRegister.wav", 0.85) }
    // Big win: faixa própria, sem loop. Não é interrompida por cliques.
    function playJackPot()          { AudioBridge.playTrack("big", sfxDir + "jackpotMusic.wav", 0.9, false) }
    function stopJackPot()          { AudioBridge.stopTrack("big") }

    function setMuted(m) { AudioBridge.setMuted(m) }
}
