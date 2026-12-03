# Monta web/dist/ com o build WebAssembly e, opcionalmente, publica no GitHub Pages.
#
# Uso:
#   .\web\deploy.ps1           -> só monta web\dist\
#   .\web\deploy.ps1 -Push     -> monta e envia para a branch gh-pages do GitHub
param(
    [switch]$Push,
    [string]$Remote = "https://github.com/ArturRegadas/Ratatouille_SlotMachine.git"
)

$ErrorActionPreference = "Stop"

$here  = Split-Path -Parent $MyInvocation.MyCommand.Path
$build = Join-Path $here "build-wasm"
$dist  = Join-Path $here "dist"

if (-not (Test-Path (Join-Path $build "appRatatouilleWeb.wasm"))) {
    throw "Build WASM não encontrado em $build. Compile antes (veja o README)."
}

# Monta a pasta de publicação do zero.
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
New-Item -ItemType Directory -Path $dist | Out-Null

# Copia o módulo WASM, o glue JS e o loader do Qt.
# O qtloader.js é OBRIGATÓRIO: ele define qtLoad(). Sem ele o site
# fica "a carregar" para sempre porque qtLoad não existe.
Copy-Item (Join-Path $build "appRatatouilleWeb.wasm") $dist
Copy-Item (Join-Path $build "appRatatouilleWeb.js")   $dist
Copy-Item (Join-Path $build "qtloader.js")            $dist
Copy-Item (Join-Path $build "assets") $dist -Recurse

if (-not (Test-Path (Join-Path $dist "qtloader.js"))) {
    throw "qtloader.js não foi copiado; a página não vai carregar."
}

# index.html usa a nossa tela de carregamento personalizada, não a padrão do Qt.
$template = Join-Path $here "index.template.html"
if (Test-Path $template) {
    Copy-Item $template (Join-Path $dist "index.html")
}
else {
    # Fallback: usa o HTML gerado pelo Qt.
    Copy-Item (Join-Path $build "appRatatouilleWeb.html") (Join-Path $dist "index.html")
}

# Logo da aba do navegador (favicon).
$favicon = Join-Path $here "favicon.svg"
if (Test-Path $favicon) {
    Copy-Item $favicon (Join-Path $dist "favicon.svg")
}

# Impede o Jekyll de ignorar arquivos que começam com "_".
New-Item -ItemType File -Path (Join-Path $dist ".nojekyll") | Out-Null

$sizeMb = [math]::Round(((Get-ChildItem $dist -Recurse -File | Measure-Object Length -Sum).Sum) / 1MB, 1)
Write-Host "dist pronto em $dist ($sizeMb MB)"

if ($Push) {
    # Repositório temporário só com o conteúdo do site. Não toca no repositório principal.
    Push-Location $dist
    try {
        git init -q -b gh-pages
        git add -A
        git commit -q -m "Deploy $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
        git push -f $Remote gh-pages:gh-pages
        if ($LASTEXITCODE -ne 0) { throw "git push falhou (código $LASTEXITCODE)." }
    }
    finally {
        Pop-Location
        Remove-Item (Join-Path $dist ".git") -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host "Publicado na branch gh-pages de $Remote"
}
else {
    Write-Host "Nada foi enviado. Para publicar, rode com -Push."
}
