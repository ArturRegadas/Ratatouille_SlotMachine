#include <QApplication>
#include <FelgoApplication>

#include <QQmlApplicationEngine>

// Uncomment this line to add Felgo Hot Reload and use hot reloading with your custom C++ code
//#include <FelgoHotReload>

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    FelgoApplication felgo;

    // Use Felgo's default font instead of platform-specific fonts
    felgo.setPreservePlatformFonts(false);

    QQmlApplicationEngine engine;
    felgo.initialize(&engine);

    // Set an optional license key from project file
    // This does not work if using Felgo Developer App, only for Felgo Cloud Builds and local builds
    felgo.setLicenseKey(PRODUCT_LICENSE_KEY);

    // On WebAssembly (and for publishing) the QML/JS files and assets are compiled into
    // the binary via Qt's resource system (qrc), so they must be loaded from "qrc:/".
    // On desktop during development we keep loading from the deployed files for faster iteration.
#ifdef Q_OS_WASM
    felgo.setMainQmlFileName(QStringLiteral("qrc:/qml/Main.qml"));
#else
    felgo.setMainQmlFileName(QStringLiteral("qml/Main.qml"));
#endif

    engine.load(QUrl(felgo.mainQmlFileName()));

    // to start your project with Felgo Hot Reload, comment (remove) the lines "felgo.setMainQmlFileName ..." & "engine.load ...",
    // and uncomment the line below
    //FelgoHotReload felgoHotReload(&engine);

    return app.exec();
}
