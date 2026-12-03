#ifndef AUDIOBRIDGE_H
#define AUDIOBRIDGE_H

#include <QObject>
#include <QString>

#ifndef Q_OS_WASM
#include <QHash>
#include <QMediaPlayer>
#include <QAudioOutput>
#include <QSoundEffect>
#endif

// Ponte de áudio exposta ao QML como o contexto "AudioBridge".
//
// Caminhos são relativos ao local onde o app está servido/instalado
// (ex.: "assets/music/MainMenuBG.ogg").
//
//  - Faixas (playTrack/stopTrack): cada "canal" toca uma música própria.
//    Ex.: "bg" = música de fundo em loop, "spin" = música durante o giro.
//  - Efeitos (playSfx/stopSfx): sons curtos que podem se sobrepor.
//
//  - WebAssembly: usa o elemento HTML5 <audio> do navegador.
//  - Desktop: usa QMediaPlayer (faixas) e QSoundEffect (efeitos).
class AudioBridge : public QObject
{
    Q_OBJECT
public:
    explicit AudioBridge(QObject *parent = nullptr);

    Q_INVOKABLE void playTrack(const QString &channel, const QString &relPath,
                               double volume, bool loop);
    Q_INVOKABLE void stopTrack(const QString &channel);
    Q_INVOKABLE void playSfx(const QString &relPath, double volume);
    Q_INVOKABLE void stopSfx(const QString &relPath);
    Q_INVOKABLE void setMuted(bool muted);

private:
#ifndef Q_OS_WASM
    struct Track {
        QMediaPlayer *player = nullptr;
        QAudioOutput *output = nullptr;
        double volume = 0.5;
    };

    QString absPath(const QString &relPath) const;
    Track &ensureTrack(const QString &channel);

    QHash<QString, Track> m_tracks;
    QHash<QString, QSoundEffect *> m_sfx;
#endif
    bool m_muted = false;
};

#endif // AUDIOBRIDGE_H
