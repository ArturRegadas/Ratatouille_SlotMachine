cmake_minimum_required(VERSION 3.16)

project(RatatouilleWeb VERSION 1.0 LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt Quick puro (sem Felgo). Funciona em Desktop e em WebAssembly.
find_package(Qt6 REQUIRED COMPONENTS Quick Multimedia QuickControls2)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appRatatouilleWeb
    main.cpp
    audiobridge.cpp
    audiobridge.h
)

# O singleton SymbolRats precisa ser marcado como tipo singleton de QML.
set_source_files_properties(qml/config/SymbolRats.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)

# Recursos binários (assets): coletados recursivamente e adicionados ao qrc do módulo.
# A música de fundo (assets/music/*.ogg) é EXCLUÍDA do qrc: no WebAssembly tocar
# arquivos grandes embutidos no resource é desencorajado (limites de memória do
# navegador). Em vez disso, os .ogg são servidos como arquivos externos ao lado
# do index.html e carregados por URL de rede (ver Sounds.qml).
file(GLOB_RECURSE WebAssets RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} assets/*)
list(FILTER WebAssets EXCLUDE REGEX "assets/(music|Sounds)/")

qt_add_qml_module(appRatatouilleWeb
    URI RatatouilleWeb
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/Sounds.qml
        qml/Chronometer.qml
        qml/TopBar.qml
        qml/BottonBar.qml
        qml/PopUpWin.qml
        qml/RulesPopup.qml
        qml/MiniGame.qml
        qml/config/SymbolRats.qml
        qml/config/SymbolData.js
        qml/slotMachine/SlotMachine.qml
        qml/slotMachine/Reel.qml
        qml/slotMachine/Symbol.qml
        qml/slotMachine/Ratatouille.qml
        qml/slotMachine/LineSymbol.qml
        qml/slotMachine/WinningLine.qml
        qml/slotMachine/WinAnalysis.qml
        qml/slotMachine/BoxWinning.qml
        qml/slotMachine/BlocksBoxWinning.qml
    RESOURCES
        ${WebAssets}
)

target_link_libraries(appRatatouilleWeb PRIVATE
    Qt6::Quick
    Qt6::Multimedia
    Qt6::QuickControls2
)

# Copia a música de fundo (.ogg) para ao lado do executável/página, para ser
# servida como arquivo externo (tanto no desktop quanto no WASM).
add_custom_command(TARGET appRatatouilleWeb POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${CMAKE_CURRENT_SOURCE_DIR}/assets/music"
            "$<TARGET_FILE_DIR:appRatatouilleWeb>/assets/music"
    COMMAND ${CMAKE_COMMAND} -E copy_directory
            "${CMAKE_CURRENT_SOURCE_DIR}/assets/Sounds"
            "$<TARGET_FILE_DIR:appRatatouilleWeb>/assets/Sounds"
)
