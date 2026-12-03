# Ratatouille Slot Machine

Caça-níquel temático de Ratatouille, desenvolvido como projeto escolar e portado para a web. O repositório reúne duas versões do mesmo jogo:

| Versão | Pasta | Tecnologia | Plataformas |
|---|---|---|---|
| Original | raiz (`qml/`, `main.cpp`, `CMakeLists.txt`) | Felgo 4 (Qt 6 + Felgo SDK) | Windows, Android, iOS, macOS |
| Web | `web/` | Qt Quick puro (Qt 6.8.3) | Navegador (WebAssembly) |

A versão web foi portada da original para Qt Quick puro, sem o Felgo, porque o Felgo exige licença comercial para distribuir builds WebAssembly.

> **Atenção:** para evitar problemas com direitos autorais da Disney, as imagens e músicas vinculadas à marca foram removidas do repositório. Se quiser usar o jogo com a arte original, coloque os arquivos nas pastas e com os nomes indicados em `removeRatatouille.txt`.

> "Boa culinária não é para os fracos de coração. É para as mentes criativas! Corações fortes! As coisas podem até dar errado, mas não se deve deixar ninguém definir seus limites a partir de sua origem. O único limite é sua alma." — Auguste Gusteau

## Sumário

1. [Introdução](#1-introdução)
2. [Recursos do jogo](#2-recursos-do-jogo)
3. [Como jogar](#3-como-jogar)
4. [Arquitetura](#4-arquitetura)
5. [Versão web](#5-versão-web)
6. [Estrutura do repositório](#6-estrutura-do-repositório)
7. [Licenças e direitos](#7-licenças-e-direitos)
8. [Autores](#8-autores)

## 1 Introdução

### 1.1 O trabalho

O projeto nasceu no segundo semestre de 2024, como atividade dos estudantes do ensino técnico integrado ao Ensino Médio do Instituto Federal de São Paulo. A tarefa era desenvolver um jogo de tema livre (sem assuntos polêmicos ou violentos), avaliado por uma banca de professores nas disciplinas de Lógica de Programação (a lógica do jogo), Princípios de Desenvolvimento Web (o site de download) e Informática (a apresentação). A banca considera interface, lógica, ideia, música e demais itens solicitados.

### 1.2 A ideia

A alta dos caça-níqueis no Brasil e as falhas na legislação motivaram o tema: o jogo é uma crítica tanto ao mau hábito de gerenciar dinheiro quanto aos jogos mercenários das grandes empresas, que usam animais como mascotes de marca. Daí a escolha do filme *Ratatouille* (2007).

### 1.3 Objetivo

Além de servir como atividade de ensino, o jogo é uma atividade recreativa e um ponto de partida para projetos maiores.

## 2 Recursos do jogo

- 5 reels com 3 linhas e 9 linhas de pagamento.
- Cartas especiais que multiplicam o prêmio, e a carta Poison, que anula a linha.
- Giros grátis a partir de sequências longas de um mesmo símbolo.
- Mini-jogo "Cozinha do Rémy", que aparece de forma rara quando a colher de pau (Wooden Spoon) cai na grade. Você escolhe um prato e revela um multiplicador.
- Crédito imediato: a aposta sai ao girar e o prêmio entra na carteira ao fim do giro.
- Música de fundo, música durante o giro e música do big win.
- Botão de regras e botão de mudo.

## 3 Como jogar

Cada retângulo visível na caça-níqueis é uma **carta**, com atributos próprios: nome, frequência por coluna, multiplicador de vitória, lista de combinações possíveis, imagem e se é especial ou não (definidos em `qml/config/SymbolRats.qml`). Por padrão, cartas não especiais combinam com cartas idênticas. O fundo das cartas é um gradiente azul (não especiais), amarelo (especiais) ou vermelho-verde (tipo veneno).

Para ganhar, é preciso formar uma combinação ao longo das linhas de vitória (definidas em `qml/slotMachine/WinAnalysis.qml`). Uma linha é válida com três ou mais cartas combinando.

- Uma carta **especial** funciona como conexão entre as cartas à frente e atrás dela.
- Uma sequência de três ou mais cartas **não especiais**, sem nenhuma especial, dá direito a dez giros grátis.
- O valor apostado é multiplicado pelo fator de vitória da primeira carta não especial e, havendo cartas especiais na linha, pelo produto dos fatores delas. Quanto mais cartas participam da combinação, maior o fator.
- Prêmios acima de 5× a aposta disparam o pop-up de **Big Win**, que se sobrepõe aos demais pop-ups.
- Só é possível sacar após uma nova aposta, e nunca enquanto houver giros grátis pendentes.

### Tabela de combinações

| Carta | Combinações | 1 | 2 | 3 | 4 | 5 | Frequência |
|---|---|---|---|---|---|---|---|
| Remy | Linguini, Kitchen, Auguste | 10X | 20X | 30X | 50X | 100X | 1 |
| Auguste | Universal, Kitchen | 4X | 5X | 10X | 20X | 30X | 1 |
| Colette | Kitchen, Linguine, Human | 1X | 2X | 4X | 15X | 20X | 2 |
| Egon | Universal | 1X | 2X | 2X | 10X | 17X | 3 |
| ChefHat | Human, Remy, Auguste | 1X | 5X | 5X | 10X | 15X | 3 |
| Linguini | Remy, Colette, Auguste, Food | 1X | 2X | 4X | 9X | 15X | 3 |
| Logo | Universal | 1X | 1X | 2X | 9X | 17X | 3 |
| Django | Food | 1X | 1X | 4X | 7X | 10X | 4 |
| Emile | Food | 1X | 2X | 4X | 7X | 10X | 4 |
| Skinner | — | 1X | 1X | 2X | 6X | 10X | 5 |
| Poison | Poison | 0X | 0X | 0X | 0X | 0X | 5 |
| Horst | Human, Universal | 2X | 2X | 4X | 2X | 2X | 2 |
| Larousse | Human, Universal | 2X | 2X | 4X | 2X | 2X | 2 |
| Seasoning | Food, Universal | 2X | 2X | 5X | 2X | 2X | 1 |
| Donut | Food, Universal | 2X | 2X | 5X | 2X | 2X | 1 |
| WoodenSpoon | Kitchen | 5X | 10X | 15X | 5X | 10X | 1 |

*Nota: no código bruto de `qml/config/SymbolRats.qml`, a carta "Auguste" aparece com o nome "Gusteau".*

## 4 Arquitetura

A estrutura do jogo é organizada em classes, para deixar a criação mais simples e abstrata. O arquivo `qml/Main.qml` gerencia tudo que acontece na tela; a lógica principal do caça-níqueis fica em `qml/slotMachine/`. A verificação de cada linha é feita pela função `check`, declarada em `qml/slotMachine/WinningLine.qml`, que confere se as posições da linha seguem as regras. O projeto busca seguir os princípios de Clean Code na medida do possível.

Todos os sons e músicas ficam em `assets/Sounds/`. As variações musicais são baseadas no filme *Ratatouille* (2007); os efeitos sonoros vêm de bancos de áudio sem direitos autorais.

## 5 Versão web

### 5.1 Pré-requisitos (Windows)

- Qt 6.8.3 com o kit `wasm_singlethread` e o kit `mingw_64` (o host, necessário para o `qt-cmake`).
- Emscripten 3.1.56 (`emsdk install 3.1.56` e `emsdk activate 3.1.56`).
- CMake 3.2x e Ninja.

A versão do Emscripten precisa bater com a do Qt. Para o Qt 6.8, use 3.1.56.

### 5.2 Build

No PowerShell, dentro de `web/`:

```powershell
# 1. Configura o ambiente do Emscripten
C:\emsdk\emsdk_env.bat

# 2. Configura e compila o WASM
C:\Qt\6.8.3\wasm_singlethread\bin\qt-cmake.bat -S . -B build-wasm -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build-wasm
```

Os arquivos saem em `web/build-wasm/`: `appRatatouilleWeb.html`, `.js`, `.wasm` e a pasta `assets/` com as músicas e os efeitos. Os arquivos de áudio ficam fora do `.wasm` de propósito, porque o navegador não toca arquivos grandes embutidos.

### 5.3 Rodar localmente

O navegador só carrega o `.wasm` a partir de um servidor HTTP. Abrir o HTML direto do disco não funciona.

```powershell
cd web\build-wasm
python -m http.server 8000
```

Depois abra http://localhost:8000/appRatatouilleWeb.html.

### 5.4 Deploy (GitHub Pages)

O script `web/deploy.ps1` monta uma pasta `web/dist/` pronta para publicar, com uma tela de carregamento própria (`web/index.template.html`) e o favicon do site (`web/favicon.svg`).

```powershell
# Só monta o dist/, sem enviar nada
.\web\deploy.ps1

# Monta e envia para a branch gh-pages do GitHub
.\web\deploy.ps1 -Push
```

Com `-Push`, o script cria um repositório temporário dentro de `dist/` e envia só esse conteúdo para a branch `gh-pages`, com `git push -f`. A branch `main` e o seu trabalho local não são alterados. Na primeira vez, ative o Pages em **Settings → Pages → Build and deployment → Deploy from a branch → gh-pages / (root)**.

O site fica em `https://<usuario>.github.io/<repositorio>/`.

## 6 Estrutura do repositório

```
qml/, main.cpp, CMakeLists.txt   versão Felgo (original)
assets/                          imagens, sons e músicas (fonte)
web/
  qml/                           versão Qt Quick puro
  assets/                        cópia de assets/ usada pelo build web
  audiobridge.cpp/.h             áudio: HTML5 Audio no WASM, Qt Multimedia no desktop
  index.template.html            tela de carregamento do site
  favicon.svg                    logo da aba do navegador
  deploy.ps1                     monta e publica o build web
```

Ao mudar algo em `assets/`, copie de novo para `web/assets/` antes de compilar a versão web. A pasta `web/assets/` não é atualizada sozinha.

## 7 Licenças e direitos

- Este projeto é licenciado sob a GNU GPL v3 (veja [LICENSE](LICENSE)). A versão web usa o Qt for WebAssembly de código aberto, que também é GPLv3 (ou comercial). Por isso o código-fonte precisa ficar disponível junto com o build publicado.
- Ratatouille é uma marca e um filme da Disney/Pixar. As imagens, os sons e as músicas vêm do material original do projeto e não são de autoria deste repositório. Verifique se você pode publicá-los antes de divulgar o site.
- O Felgo é proprietário. A versão original só pode ser distribuída com a licença correspondente.

## 8 Autores

- [Artur Regadas](https://github.com/ArturRegadas)
- [Cristiano Sanchez](https://github.com/CastCris)
