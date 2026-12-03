#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include "audiobridge.h"

// Versão web (Qt for WebAssembly, Qt Quick puro, sem Felgo).
// No WASM todos os recursos (QML, JS, assets) são compilados no binário via qrc,
// portanto carregamos o Main.qml a partir do módulo QML (qrc).
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Estilo "Basic" permite customizar contentItem/background dos controles
    // (o estilo nativo não permite). Necessário para o botão do popup de regras.
    QQuickStyle::setStyle("Basic");

    QQmlApplicationEngine engine;

    // Ponte de áudio disponível para todo o QML como "AudioBridge".
    AudioBridge audioBridge;
    engine.rootContext()->setContextProperty("AudioBridge", &audioBridge);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("RatatouilleWeb", "Main");

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
