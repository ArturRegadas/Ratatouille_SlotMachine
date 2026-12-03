# Ratatouille Slot Machine

Caça-níquel temático de Ratatouille, com duas versões no mesmo repositório:

| Versão | Pasta | Tecnologia | Plataformas |
|---|---|---|---|
| Original | raiz (`qml/`, `main.cpp`, `CMakeLists.txt`) | Felgo 4 (Qt 6 + Felgo SDK) | Windows, Android, iOS, macOS |
| Web | `web/` | Qt Quick puro (Qt 6.8.3) | Navegador (WebAssembly) |

A versão web foi portada da original para Qt Quick puro, sem o Felgo, porque o Felgo exige licença comercial para distribuir builds WebAssembly.

## Recursos do jogo

- 5 reels com 3 linhas e 9 linhas de pagamento.
- Cartas especiais que multiplicam o prêmio, e a carta Poison, que anula a linha.
- Giros grátis a partir de sequências longas de um mesmo símbolo.
- Mini-jogo "Cozinha do Rémy", que aparece de forma rara quando a colher de pau (Wooden Spoon) cai na grade. Você escolhe um prato e revela um multiplicador.
- Crédito imediato: a aposta sai ao girar e o prêmio entra na carteira ao fim do giro.
- Música de fundo, música durante o giro e música do big win.
- Botão de regras e botão de mudo.

## Versão web

### Pré-requisitos (Windows)

- Qt 6.8.3 com o kit `wasm_singlethread` e o kit `mingw_64` (o host, necessário para o `qt-cmake`).
- Emscripten 3.1.56 (`emsdk install 3.1.56` e `emsdk activate 3.1.56`).
- CMake 3.2x e Ninja.

A versão do Emscripten precisa bater com a do Qt. Para o Qt 6.8, use 3.1.56.

### Build

No PowerShell, dentro de `web/`:

```powershell
# 1. Configura o ambiente do Emscripten
C:\emsdk\emsdk_env.bat

# 2. Configura e compila o WASM
C:\Qt\6.8.3\wasm_singlethread\bin\qt-cmake.bat -S . -B build-wasm -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build-wasm
```

Os arquivos saem em `web/build-wasm/`: `appRatatouilleWeb.html`, `.js`, `.wasm` e a pasta `assets/` com as músicas e os efeitos. Os arquivos de áudio ficam fora do `.wasm` de propósito, porque o navegador não toca arquivos grandes embutidos.

### Rodar localmente

O navegador só carrega o `.wasm` a partir de um servidor HTTP. Abrir o HTML direto do disco não funciona.

```powershell
cd web\build-wasm
python -m http.server 8000
```

Depois abra http://localhost:8000/appRatatouilleWeb.html.

### Deploy (GitHub Pages)

O script `web/deploy.ps1` monta uma pasta `web/dist/` pronta para publicar.

```powershell
# Só monta o dist/, sem enviar nada
.\web\deploy.ps1

# Monta e envia para a branch gh-pages do GitHub
.\web\deploy.ps1 -Push
```

Com `-Push`, o script cria um repositório temporário dentro de `dist/` e envia só esse conteúdo para a branch `gh-pages`, com `git push -f`. A branch `main` e o seu trabalho local não são alterados. Na primeira vez, ative o Pages em **Settings → Pages → Build and deployment → Deploy from a branch → gh-pages / (root)**.

O site fica em `https://<usuario>.github.io/<repositorio>/`.

## Estrutura

```
qml/, main.cpp, CMakeLists.txt   versão Felgo (original)
assets/                          imagens, sons e músicas (fonte)
web/
  qml/                           versão Qt Quick puro
  assets/                        cópia de assets/ usada pelo build web
  audiobridge.cpp/.h             áudio: HTML5 Audio no WASM, Qt Multimedia no desktop
  deploy.ps1                     monta e publica o build web
```

Ao mudar algo em `assets/`, copie de novo para `web/assets/` antes de compilar a versão web. A pasta `web/assets/` não é atualizada sozinha.

## Licenças e direitos

- Este projeto é licenciado sob a GNU GPL v3 (veja [LICENSE](LICENSE)). A versão web usa o Qt for WebAssembly de código aberto, que também é GPLv3 (ou comercial). Por isso o código-fonte precisa ficar disponível junto com o build publicado.
- Ratatouille é uma marca e um filme da Disney/Pixar. As imagens, os sons e as músicas vêm do material original do projeto e não são de autoria deste repositório. Verifique se você pode publicá-los antes de divulgar o site.
- O Felgo é proprietário. A versão original só pode ser distribuída com a licença correspondente.
