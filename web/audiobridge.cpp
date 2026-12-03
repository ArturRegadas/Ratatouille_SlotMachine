#include "audiobridge.h"

#include <QCoreApplication>
#include <QDir>
#include <QUrl>
#include <utility>

#ifdef Q_OS_WASM
#include <emscripten.h>

// Todo o áudio na web fica no lado JavaScript (HTML5 Audio).
// Os arquivos são servidos ao lado do index.html, por isso os caminhos são relativos.
//
// window.__tracks[canal] = { el, url, vol, wanted }
//   wanted = o jogo quer que a faixa esteja tocando. Se o navegador bloquear o
//   áudio antes de um clique, a faixa é retomada no próximo clique/tecla.

EM_JS(void, js_audio_init, (), {
    if (window.__audioInit) return;
    window.__audioInit = true;
    window.__audioMuted = false;
    window.__tracks = {};
    window.__sfxCache = {};
    window.__sfxActive = {};
    var retry = function () {
        if (window.__audioMuted) return;
        for (var c in window.__tracks) {
            var t = window.__tracks[c];
            if (t.wanted && t.el && t.el.paused) t.el.play().catch(function () {});
        }
    };
    document.addEventListener('pointerdown', retry, true);
    document.addEventListener('keydown', retry, true);
});

EM_JS(void, js_track_play, (const char *chan, const char *url, double vol, int loop), {
    var c = UTF8ToString(chan);
    var u = UTF8ToString(url);
    var t = window.__tracks[c];
    if (!t) t = window.__tracks[c] = { el: null, url: null, vol: vol, wanted: false };
    if (!t.el || t.url !== u) {
        if (t.el) t.el.pause();
        t.el = new Audio(u);
        t.url = u;
        t.el.onended = function () { t.wanted = false; };
    } else {
        try { t.el.currentTime = 0; } catch (e) {}
    }
    t.el.loop = !!loop;
    t.vol = vol;
    t.wanted = true;
    t.el.volume = window.__audioMuted ? 0 : vol;
    t.el.play().catch(function () {});
});

EM_JS(void, js_track_stop, (const char *chan), {
    var t = window.__tracks[UTF8ToString(chan)];
    if (!t) return;
    t.wanted = false;
    if (t.el) {
        t.el.pause();
        try { t.el.currentTime = 0; } catch (e) {}
    }
});

EM_JS(void, js_sfx_play, (const char *url, double vol), {
    if (window.__audioMuted) return;
    var u = UTF8ToString(url);
    // Cada disparo usa um clone do elemento já carregado: sons podem se sobrepor
    // sem cortar o anterior, o que evita os estalos de reiniciar o mesmo áudio.
    if (!window.__sfxCache[u]) window.__sfxCache[u] = new Audio(u);
    var a = window.__sfxCache[u].cloneNode();
    a.volume = vol;
    if (!window.__sfxActive[u]) window.__sfxActive[u] = [];
    window.__sfxActive[u].push(a);
    a.onended = function () {
        var list = window.__sfxActive[u];
        var i = list ? list.indexOf(a) : -1;
        if (i >= 0) list.splice(i, 1);
    };
    a.play().catch(function () {});
});

EM_JS(void, js_sfx_stop, (const char *url), {
    var u = UTF8ToString(url);
    var list = window.__sfxActive[u] || [];
    for (var i = 0; i < list.length; ++i) list[i].pause();
    window.__sfxActive[u] = [];
});

EM_JS(void, js_set_muted, (int muted), {
    window.__audioMuted = !!muted;
    for (var c in window.__tracks) {
        var t = window.__tracks[c];
        if (t.el) t.el.volume = window.__audioMuted ? 0 : t.vol;
    }
    if (window.__audioMuted) {
        for (var k in window.__sfxActive) {
            var list = window.__sfxActive[k];
            for (var i = 0; i < list.length; ++i) list[i].pause();
        }
    }
});
#endif

AudioBridge::AudioBridge(QObject *parent)
    : QObject(parent)
{
#ifdef Q_OS_WASM
    js_audio_init();
#endif
}

#ifndef Q_OS_WASM
QString AudioBridge::absPath(const QString &relPath) const
{
    return QDir(QCoreApplication::applicationDirPath()).filePath(relPath);
}

AudioBridge::Track &AudioBridge::ensureTrack(const QString &channel)
{
    Track &t = m_tracks[channel];
    if (!t.player) {
        t.player = new QMediaPlayer(this);
        t.output = new QAudioOutput(this);
        t.player->setAudioOutput(t.output);
    }
    return t;
}
#endif

void AudioBridge::playTrack(const QString &channel, const QString &relPath,
                            double volume, bool loop)
{
#ifdef Q_OS_WASM
    js_track_play(channel.toUtf8().constData(), relPath.toUtf8().constData(),
                  volume, loop ? 1 : 0);
#else
    Track &t = ensureTrack(channel);
    t.volume = volume;
    t.output->setVolume(m_muted ? 0.0f : static_cast<float>(volume));
    t.player->setSource(QUrl::fromLocalFile(absPath(relPath)));
    t.player->setLoops(loop ? QMediaPlayer::Infinite : QMediaPlayer::Once);
    t.player->play();
#endif
}

void AudioBridge::stopTrack(const QString &channel)
{
#ifdef Q_OS_WASM
    js_track_stop(channel.toUtf8().constData());
#else
    if (m_tracks.contains(channel))
        m_tracks[channel].player->stop();
#endif
}

void AudioBridge::playSfx(const QString &relPath, double volume)
{
#ifdef Q_OS_WASM
    js_sfx_play(relPath.toUtf8().constData(), volume);
#else
    QSoundEffect *eff = m_sfx.value(relPath, nullptr);
    if (!eff) {
        eff = new QSoundEffect(this);
        eff->setSource(QUrl::fromLocalFile(absPath(relPath)));
        m_sfx.insert(relPath, eff);
    }
    eff->setVolume(static_cast<float>(volume));
    eff->setMuted(m_muted);
    eff->play();
#endif
}

void AudioBridge::stopSfx(const QString &relPath)
{
#ifdef Q_OS_WASM
    js_sfx_stop(relPath.toUtf8().constData());
#else
    if (QSoundEffect *eff = m_sfx.value(relPath, nullptr))
        eff->stop();
#endif
}

void AudioBridge::setMuted(bool muted)
{
    m_muted = muted;
#ifdef Q_OS_WASM
    js_set_muted(muted ? 1 : 0);
#else
    for (Track &t : m_tracks)
        if (t.output)
            t.output->setVolume(muted ? 0.0f : static_cast<float>(t.volume));
    for (QSoundEffect *eff : std::as_const(m_sfx))
        eff->setMuted(muted);
#endif
}
